// Kanavella service worker: web uygulaması ilk yüklemeden sonra çevrimdışı açılır
// (şartname §9, K14).
//
// Strateji: önce ağ, ağ yoksa önbellek. Başarılı her aynı-kaynak GET yanıtı
// önbelleğe yazılır; çevrimiçiyken her zaman güncel dosya gelir, eski sürüm
// takılı kalmaz. Yalnız uygulama dosyaları saklanır: fotoğraflar ve projeler
// IndexedDB'dedir, buraya hiç gelmez. Başka siteye giden istek yoktur; olsa da
// dokunulmaz.
'use strict';

const CACHE = 'kanavella-offline-v1';
// pdf.js yalnız PDF önizlemesinde istenir; ilk yüklemede önbelleğe alınmazsa çevrimdışı önizleme açılmaz.
const SHELL = ['./', 'index.html', 'flutter_bootstrap.js', 'main.dart.js', 'manifest.json', 'favicon.png', 'pdfjs/pdf.min.mjs', 'pdfjs/pdf.worker.min.mjs'];

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      Promise.all(SHELL.map((url) => cache.add(url).catch(() => undefined))),
    ),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      for (const key of await caches.keys()) {
        if (key.startsWith('kanavella-') && key !== CACHE) await caches.delete(key);
      }
      await self.clients.claim();
    })(),
  );
});

function isSameOrigin(url) {
  return new URL(url, self.location.href).origin === self.location.origin;
}

function isStorable(response) {
  return response.ok && response.type === 'basic' && !response.redirected;
}

async function fromCache(cache, request) {
  const hit = await cache.match(request, { ignoreSearch: true });
  if (hit) return hit;
  if (request.mode === 'navigate') {
    return (await cache.match('index.html')) || (await cache.match('./'));
  }
  return undefined;
}

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET' || !isSameOrigin(request.url)) return;
  if (request.headers.has('range')) return;
  event.respondWith(
    (async () => {
      const cache = await caches.open(CACHE);
      try {
        const response = await fetch(request);
        if (isStorable(response)) event.waitUntil(cache.put(request, response.clone()));
        return response;
      } catch (error) {
        const cached = await fromCache(cache, request);
        if (cached) return cached;
        throw error;
      }
    })(),
  );
});

// Sayfa, worker denetime geçmeden önce yüklediği dosyaları ilk kareden sonra bildirir.
self.addEventListener('message', (event) => {
  const data = event.data;
  if (!data || data.type !== 'kanavella-cache' || !Array.isArray(data.urls)) return;
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      for (const url of data.urls) {
        if (typeof url !== 'string' || !isSameOrigin(url)) continue;
        if (await cache.match(url, { ignoreSearch: true })) continue;
        try {
          const response = await fetch(url);
          if (isStorable(response)) await cache.put(url, response);
        } catch (_) {
          // En iyi çaba: bir sonraki çevrimiçi açılışta yeniden denenir.
        }
      }
    })(),
  );
});
