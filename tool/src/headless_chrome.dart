// Web denetim araçlarının ortak kısmı: yerel dosya sunucusu ve DevTools protokolüyle sürülen başsız Chrome.
// Yalnız geliştirme araçları içindir; uygulamaya dahil edilmez.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// `--ad=değer` biçimindeki komut satırı seçeneği.
String option(List<String> args, String name, String fallback) {
  final prefix = '--$name=';
  for (final a in args) {
    if (a.startsWith(prefix)) return a.substring(prefix.length);
  }
  return fallback;
}

/// Sonucu yazar ve çıkar. Chrome alt süreçleri bağlı akışları açık tutabildiği için araç onları beklemez.
Never report(List<String> failures) {
  stdout.writeln(failures.isEmpty ? 'SONUÇ: GEÇTİ' : 'SONUÇ: BAŞARISIZ');
  for (final f in failures) {
    stdout.writeln('  - $f');
  }
  exit(failures.isEmpty ? 0 : 1);
}

/// Geçici profille açılan başsız Chrome ve ilk sayfası.
class HeadlessChrome {
  HeadlessChrome._(this._browser, this._profile, this.page);

  static Future<HeadlessChrome> start(List<String> args) async {
    final chrome = option(args, 'chrome', Platform.isWindows ? r'C:\Program Files\Google\Chrome\Application\chrome.exe' : 'google-chrome');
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
      // bekletebiliyor. Burada çizim hızı denetlenmez.
      '--use-angle=swiftshader',
      '--enable-unsafe-swiftshader',
      '--window-size=412,915',
      'about:blank',
    ]);
    try {
      return HeadlessChrome._(browser, profile, await Cdp.connect(await _devToolsPage(profile)));
    } catch (_) {
      await _closeBrowser(browser, null);
      await _deleteProfile(profile);
      rethrow;
    }
  }

  final Process _browser;
  final Directory _profile;
  final Cdp page;

  Future<void> close() async {
    await _closeBrowser(_browser, page);
    if (!await _deleteProfile(_profile)) stdout.writeln('Geçici Chrome profili silinemedi, elle silinebilir: ${_profile.path}');
  }
}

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

Future<HttpServer> serve(Directory root) async {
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
Future<void> _closeBrowser(Process browser, Cdp? page) async {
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

class Cdp {
  Cdp(this._ws) {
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

  static Future<Cdp> connect(String url) async => Cdp(await WebSocket.connect(url));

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

Future<void> screenshot(Cdp cdp, File file) async {
  final r = await cdp.send('Page.captureScreenshot', {'format': 'png'});
  file.writeAsBytesSync(base64Decode(r['data'] as String));
}
