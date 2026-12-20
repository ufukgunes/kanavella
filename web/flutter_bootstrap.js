{{flutter_js}}
{{flutter_build_config}}

// Kanavella üçüncü taraf sunucusuna istek göndermez (şartname §1, K14):
// CanvasKit gstatic CDN yerine uygulamanın kendi canvaskit/ klasöründen yüklenir.
// Motorun eksik glif için yedek yazı tipi araması da bu sitede kalır; bulunamayan
// glif indirilmez (Latin harflerinin tümü paketteki Noto Sans'ta var).
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: 'canvaskit/',
    fontFallbackBaseUrl: 'fonts/',
  },
});

// İlk yüklemeden sonra çevrimdışı açılma (şartname §9). Flutter'ın kendi service
// worker'ı kullanımdan kalktı ve yalnız kendini siler; Kanavella kendi
// kanavella_sw.js dosyasını kaydeder. İlk kare çizildikten sonra sayfa, worker
// devreye girmeden önce yüklediği dosyaları bildirir; böylece tek ziyaret yeter.
if ('serviceWorker' in navigator) {
  const registration = navigator.serviceWorker.register('kanavella_sw.js');
  window.addEventListener('flutter-first-frame', () => {
    registration
      .then(() => navigator.serviceWorker.ready)
      .then((ready) => {
        const worker = ready.active;
        if (!worker) return;
        const urls = performance
          .getEntriesByType('resource')
          .map((entry) => entry.name)
          .filter((url) => url.startsWith(location.origin));
        urls.push(location.href.split('#')[0]);
        worker.postMessage({ type: 'kanavella-cache', urls });
      })
      .catch((error) => console.warn('Kanavella: çevrimdışı önbellek kurulamadı', error));
  }, { once: true });
}
