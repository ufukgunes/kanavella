// Web çevrimdışı ve üçüncü taraf isteği denetimi (şartname §9, K14).
//
// Kullanım (önce `flutter build web --release`):
//   dart run tool/web_offline_check.dart [--chrome=<chrome.exe>] [--out=<klasör>]
//
// 1. build/web klasörünü yerel bir HTTP sunucusuyla sunar.
// 2. Başsız Chrome'u DevTools protokolüyle açar, uygulamanın ilk karesini bekler
//    ve service worker önbelleğinin dolmasını izler.
// 3. Sunucuyu tamamen kapatır (gerçek ağ kesintisi), sayfayı yeniden yükler ve
//    uygulamanın yine açıldığını doğrular.
// 4. Sayfanın yaptığı tüm istekleri kaydeder; başka siteye giden istek varsa
//    başarısız sayılır. İki ekran görüntüsü kaydeder.
// 5. PDF önizlemesinin kullandığı pdf.js dosyalarının paketten geldiğini ve
//    çevrimdışı yüklendiğini doğrular.
//
// Yalnız geliştirme aracıdır; uygulamaya dahil edilmez.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _cacheName = 'kanavella-offline-v1';

Future<void> main(List<String> args) async {
  String opt(String name, String fallback) {
    final prefix = '--$name=';
    for (final a in args) {
      if (a.startsWith(prefix)) return a.substring(prefix.length);
    }
    return fallback;
  }

  final webDir = Directory(opt('web', 'build/web'));
  final chrome = opt('chrome', r'C:\Program Files\Google\Chrome\Application\chrome.exe');
  final outDir = Directory(opt('out', Directory.systemTemp.path));
  if (!File('${webDir.path}/index.html').existsSync()) {
    stderr.writeln('build/web/index.html yok. Önce: flutter build web --release');
    exit(2);
  }
  outDir.createSync(recursive: true);

  final server = await _serve(webDir);
  final origin = 'http://127.0.0.1:${server.port}';
  stdout.writeln('Sunucu: $origin');

  final profile = Directory.systemTemp.createTempSync('kanavella_chrome_');
  final browser = await Process.start(chrome, [
    '--headless=new',
    '--remote-debugging-port=0',
    '--user-data-dir=${profile.path}',
    '--no-first-run',
    '--no-default-browser-check',
    // Yeni profil her koşuda onlarca MB tarayıcı bileşeni indirmesin; denetlenen sayfanın isteklerini etkilemez.
    '--disable-component-update',
    '--disable-background-networking',
    // Yazılımsal çizim: ekran kartı sürücüsü takılırsa Flutter'ın açılıştaki WebGL yoklaması sayfayı dakikalarca
    // bekletebiliyor. Burada çizim hızı değil, çevrimdışı açılış denetlenir.
    '--use-angle=swiftshader',
    '--enable-unsafe-swiftshader',
    '--window-size=412,915',
    'about:blank',
  ]);
  final failures = <String>[];
  _Cdp? page;
  try {
    final wsUrl = await _devToolsPage(profile);
    final cdp = page = await _Cdp.connect(wsUrl);
    final requests = <String>[];
    final console = <String>[];
    cdp.events.listen((e) {
      final method = e['method'] as String?;
      final params = (e['params'] as Map?) ?? const {};
      if (method == 'Network.requestWillBeSent') {
        requests.add((params['request'] as Map)['url'] as String);
      } else if (method == 'Runtime.consoleAPICalled') {
        final type = params['type'];
        if (type == 'error' || type == 'warning') {
          final text = ((params['args'] as List?) ?? const []).map((a) => (a as Map)['value'] ?? a['description'] ?? '').join(' ');
          console.add('$type: $text');
        }
      } else if (method == 'Runtime.exceptionThrown') {
        console.add('exception: ${(params['exceptionDetails'] as Map?)?['text']}');
      }
    });
    await cdp.send('Page.enable');
    await cdp.send('Network.enable');
    await cdp.send('Runtime.enable');
    await cdp.send('Page.addScriptToEvaluateOnNewDocument', {
      'source': "window.addEventListener('flutter-first-frame', () => { window.__kanavellaFirstFrame = Date.now(); });",
    });

    // ---- 1. çevrimiçi ilk açılış
    final t0 = DateTime.now();
    await cdp.send('Page.navigate', {'url': '$origin/'});
    final online = await _waitFirstFrame(cdp, const Duration(minutes: 2));
    stdout.writeln('Çevrimiçi ilk kare: ${online ? '${DateTime.now().difference(t0).inMilliseconds} ms' : 'GELMEDİ'}');
    if (!online) failures.add('çevrimiçi açılışta ilk kare gelmedi');

    final cached = await _waitCacheStable(cdp);
    stdout.writeln('Önbellekteki dosya: ${cached.length}');
    for (final must in [
      'main.dart.js',
      'flutter_bootstrap.js',
      'canvaskit.wasm',
      'NotoSans-Regular.ttf',
      'FontManifest.json',
      'pdfjs/pdf.min.mjs',
      'pdfjs/pdf.worker.min.mjs',
    ]) {
      if (!cached.any((u) => u.contains(must))) failures.add('önbellekte yok: $must');
    }
    await _screenshot(cdp, File('${outDir.path}/kanavella_web_online.png'));

    // ---- 2. sunucu kapalı: gerçek çevrimdışı
    await server.close(force: true);
    stdout.writeln('Sunucu kapatıldı; sayfa yeniden yükleniyor.');
    final t1 = DateTime.now();
    await cdp.eval('window.__kanavellaFirstFrame = 0');
    await cdp.send('Page.reload', {'ignoreCache': false});
    final offline = await _waitFirstFrame(cdp, const Duration(minutes: 1));
    stdout.writeln('Çevrimdışı ilk kare: ${offline ? '${DateTime.now().difference(t1).inMilliseconds} ms' : 'GELMEDİ'}');
    if (!offline) failures.add('çevrimdışı açılışta ilk kare gelmedi');
    await Future<void>.delayed(const Duration(seconds: 2));
    await _screenshot(cdp, File('${outDir.path}/kanavella_web_offline.png'));

    // ---- 2b. PDF önizlemesinin kullandığı pdf.js paketten ve çevrimdışı yüklenir (dış adresten değil)
    Object? pdfJs;
    try {
      pdfJs = await cdp.eval(
        "(async () => { const b = window.dartPdfJsBaseUrl || ''; const m = await import(b + 'pdf.min.mjs'); "
        "const w = await fetch(b + 'pdf.worker.min.mjs'); return b + ' ' + (typeof m.getDocument) + ' ' + w.ok; })()",
      );
    } catch (e) {
      pdfJs = 'hata: $e';
    }
    stdout.writeln('pdf.js (çevrimdışı): $pdfJs');
    if (pdfJs != '$origin/pdfjs/ function true') failures.add('pdf.js çevrimdışı yüklenemedi: $pdfJs');

    // ---- 2c. Paketteki pdf.js, uygulamanın ürettiği örnek PDF'i çevrimdışı açıp ilk sayfayı çizer
    final sample = File(opt('pdf', 'samples/parrot-84x56.pdf'));
    if (sample.existsSync()) {
      Object? rendered;
      try {
        rendered = await cdp.eval('''
(async () => {
  const b = window.dartPdfJsBaseUrl;
  const m = await import(b + 'pdf.min.mjs');
  m.GlobalWorkerOptions.workerSrc = b + 'pdf.worker.min.mjs';
  const raw = atob("${base64Encode(sample.readAsBytesSync())}");
  const data = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) data[i] = raw.charCodeAt(i);
  const doc = await m.getDocument({ data }).promise;
  const page = await doc.getPage(1);
  const viewport = page.getViewport({ scale: 1 });
  const canvas = document.createElement('canvas');
  canvas.width = Math.ceil(viewport.width);
  canvas.height = Math.ceil(viewport.height);
  const ctx = canvas.getContext('2d');
  await page.render({ canvasContext: ctx, canvas, viewport }).promise;
  const px = ctx.getImageData(0, 0, canvas.width, canvas.height).data;
  let ink = 0;
  for (let i = 0; i < px.length; i += 4) if (px[i + 3] > 0 && px[i] + px[i + 1] + px[i + 2] < 720) ink++;
  return doc.numPages + ' sayfa, ilk sayfa ' + canvas.width + 'x' + canvas.height + ', boyalı piksel ' + (ink > 1000 ? 'var' : 'YOK');
})()''');
      } catch (e) {
        rendered = 'hata: $e';
      }
      stdout.writeln('Örnek PDF (çevrimdışı): $rendered');
      if (rendered is! String || !rendered.endsWith('boyalı piksel var')) failures.add('örnek PDF çevrimdışı çizilemedi: $rendered');
    }

    // ---- 3. üçüncü taraf istekleri
    final foreign = requests.where((u) => !u.startsWith(origin) && !u.startsWith('data:') && !u.startsWith('blob:') && u != 'about:blank').toSet();
    stdout.writeln('Sayfa isteği: ${requests.length}, başka siteye: ${foreign.length}');
    for (final u in foreign) {
      stdout.writeln('  ! $u');
      failures.add('üçüncü taraf isteği: $u');
    }
    if (console.isNotEmpty) {
      stdout.writeln('Konsol uyarı/hataları (${console.length}):');
      for (final c in console.take(20)) {
        stdout.writeln('  $c');
      }
    }
  } finally {
    await _closeBrowser(browser, page);
    if (!await _deleteProfile(profile)) stdout.writeln('Geçici Chrome profili silinemedi, elle silinebilir: ${profile.path}');
  }
  stdout.writeln('Ekran görüntüleri: ${outDir.path}');
  if (failures.isEmpty) {
    stdout.writeln('SONUÇ: GEÇTİ');
  } else {
    stdout.writeln('SONUÇ: BAŞARISIZ');
    for (final f in failures) {
      stdout.writeln('  - $f');
    }
    exitCode = 1;
  }
  // Chrome alt süreçleri bağlı akışları açık tutabilir; araç beklemeden çıkar.
  exit(exitCode);
}

// ------------------------------------------------------------------ sunucu

const _types = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript; charset=utf-8',
  'mjs': 'text/javascript; charset=utf-8',
  'json': 'application/json',
  'wasm': 'application/wasm',
  'png': 'image/png',
  'ico': 'image/x-icon',
  'ttf': 'font/ttf',
  'otf': 'font/otf',
  'woff2': 'font/woff2',
  'txt': 'text/plain; charset=utf-8',
};

Future<HttpServer> _serve(Directory root) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final base = root.absolute.uri;
  server.listen((req) async {
    var path = Uri.decodeComponent(req.uri.path);
    if (path.endsWith('/')) path += 'index.html';
    final target = base.resolve(path.substring(1));
    final file = File.fromUri(target);
    final res = req.response;
    if (!target.toString().startsWith(base.toString()) || !file.existsSync()) {
      res.statusCode = HttpStatus.notFound;
      await res.close();
      return;
    }
    final ext = path.contains('.') ? path.substring(path.lastIndexOf('.') + 1) : '';
    res.headers.set(HttpHeaders.contentTypeHeader, _types[ext] ?? 'application/octet-stream');
    res.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    await res.addStream(file.openRead());
    await res.close();
  });
  return server;
}

// ------------------------------------------------------------------ DevTools

Future<String> _devToolsPage(Directory profile) async {
  final portFile = File('${profile.path}/DevToolsActivePort');
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (DateTime.now().isBefore(deadline)) {
    if (portFile.existsSync()) {
      final client = HttpClient();
      try {
        // Chrome dosyayı o an yazıyorsa okuma hata verir ya da boş döner; sonraki turda yeniden denenir.
        final port = portFile.readAsLinesSync().first.trim();
        final req = await client.getUrl(Uri.parse('http://127.0.0.1:$port/json/list'));
        final res = await req.close();
        final list = jsonDecode(await res.transform(utf8.decoder).join()) as List;
        for (final t in list.cast<Map>()) {
          if (t['type'] == 'page') return t['webSocketDebuggerUrl'] as String;
        }
      } catch (_) {
        // DevTools henüz hazır değil.
      } finally {
        client.close();
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  throw StateError('Chrome DevTools açılamadı');
}

/// Önce düzgün kapanması istenir; olmazsa zorla sonlandırılır. Windows'ta yalnız ana süreci sonlandırmak alt süreçleri
/// açık bırakabildiği için bütün ağaç kapatılır.
Future<void> _closeBrowser(Process browser, _Cdp? page) async {
  try {
    await page?.send('Browser.close').timeout(const Duration(seconds: 5));
  } catch (_) {
    // Bağlantı yanıt gelmeden kapanabilir.
  }
  await browser.exitCode.timeout(
    const Duration(seconds: 10),
    onTimeout: () async {
      if (Platform.isWindows) {
        await Process.run('taskkill', ['/PID', '${browser.pid}', '/T', '/F']);
      } else {
        browser.kill();
      }
      return browser.exitCode.timeout(const Duration(seconds: 10), onTimeout: () => -1);
    },
  );
}

/// Chrome kapandıktan sonra dosyalarını hemen bırakmayabilir; bir süre yeniden denenir. Profil silinmezse her koşuda
/// geçici klasörde onlarca MB birikir.
Future<bool> _deleteProfile(Directory profile) async {
  final deadline = DateTime.now().add(const Duration(seconds: 20));
  while (true) {
    try {
      if (profile.existsSync()) profile.deleteSync(recursive: true);
      return true;
    } on FileSystemException {
      if (DateTime.now().isAfter(deadline)) return false;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}

class _Cdp {
  _Cdp(this._ws) {
    _ws.listen((raw) {
      final msg = jsonDecode(raw as String) as Map<String, dynamic>;
      final id = msg['id'];
      if (id is int) {
        final c = _pending.remove(id);
        if (c == null) return;
        if (msg['error'] != null) {
          c.completeError(StateError('${msg['error']}'));
        } else {
          c.complete((msg['result'] as Map?)?.cast<String, dynamic>() ?? const {});
        }
      } else {
        _events.add(msg);
      }
    });
  }

  static Future<_Cdp> connect(String url) async => _Cdp(await WebSocket.connect(url));

  final WebSocket _ws;
  final _pending = <int, Completer<Map<String, dynamic>>>{};
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  int _next = 1;

  Stream<Map<String, dynamic>> get events => _events.stream;

  Future<Map<String, dynamic>> send(String method, [Map<String, dynamic>? params]) {
    final id = _next++;
    final c = Completer<Map<String, dynamic>>();
    _pending[id] = c;
    _ws.add(jsonEncode({'id': id, 'method': method, 'params': params ?? const {}}));
    return c.future.timeout(const Duration(seconds: 60));
  }

  Future<Object?> eval(String expression, {Duration timeout = const Duration(seconds: 60)}) async {
    final r = await send('Runtime.evaluate', {'expression': expression, 'awaitPromise': true, 'returnByValue': true}).timeout(timeout);
    return (r['result'] as Map?)?['value'];
  }
}

/// Sayfa yenilenirken gönderilen soru uzun süre yanıtsız kalabilir. Her soru kısa süre beklenip yeniden sorulur; yoksa
/// yanıtsız tek soru bütün süreyi yer ve açılmış sayfa "açılmadı" sayılabilir.
Future<bool> _waitFirstFrame(_Cdp cdp, Duration timeout) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    try {
      if (await cdp.eval('window.__kanavellaFirstFrame || 0', timeout: const Duration(seconds: 3)) case final num v when v > 0) return true;
    } catch (_) {
      // Sayfa yeniden yüklenirken değerlendirme düşebilir.
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
  return false;
}

Future<List<String>> _waitCacheStable(_Cdp cdp) async {
  var last = <String>[];
  var stableRounds = 0;
  final deadline = DateTime.now().add(const Duration(seconds: 60));
  while (DateTime.now().isBefore(deadline) && stableRounds < 3) {
    await Future<void>.delayed(const Duration(seconds: 1));
    final v = await cdp.eval("caches.open('$_cacheName').then((c) => c.keys()).then((ks) => ks.map((r) => r.url))");
    final now = (v as List?)?.cast<String>() ?? const <String>[];
    stableRounds = now.length == last.length && now.isNotEmpty ? stableRounds + 1 : 0;
    last = now;
  }
  return last;
}

Future<void> _screenshot(_Cdp cdp, File file) async {
  final r = await cdp.send('Page.captureScreenshot', {'format': 'png'});
  file.writeAsBytesSync(base64Decode(r['data'] as String));
}
