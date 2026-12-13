
const prefix = 'magen-emet:' + self.registration.scope + ':';
const cacheName = prefix + "be1600372c7a441b823d";
const files = ["site/assets/AssetManifest.bin", "site/assets/AssetManifest.bin.json", "site/assets/FontManifest.json", "site/assets/NOTICES", "site/assets/assets/art/folio.png", "site/assets/assets/content/modules.json", "site/assets/assets/content/starter.json", "site/assets/assets/fonts/NotoSans-Bold.ttf", "site/assets/assets/fonts/NotoSans-Regular.ttf", "site/assets/assets/fonts/NotoSansImperialAramaic-Regular.ttf", "site/assets/assets/fonts/NotoSerifDisplay-Italic.ttf", "site/assets/assets/fonts/NotoSerifDisplay-Regular.ttf", "site/assets/assets/fonts/NotoSerifHebrew-Regular.ttf", "site/assets/assets/fonts/Roboto-Regular.ttf", "site/assets/assets/licenses/Noto.txt", "site/assets/assets/licenses/Roboto.txt", "site/assets/assets/licenses/SQLite.txt", "site/assets/fonts/MaterialIcons-Regular.otf", "site/assets/packages/material_ui/shaders/ink_sparkle.frag", "site/assets/shaders/ink_sparkle.frag", "site/assets/shaders/stretch_effect.frag", "site/canvaskit/canvaskit.js", "site/canvaskit/canvaskit.wasm", "site/canvaskit/chromium/canvaskit.js", "site/canvaskit/chromium/canvaskit.wasm", "site/canvaskit/skwasm.js", "site/canvaskit/skwasm.wasm", "site/canvaskit/skwasm_heavy.js", "site/canvaskit/skwasm_heavy.wasm", "site/canvaskit/webparagraph/canvaskit.js", "site/canvaskit/webparagraph/canvaskit.wasm", "site/canvaskit/wimp.js", "site/canvaskit/wimp.wasm", "site/favicon.png", "site/flutter.js", "site/flutter_bootstrap.js", "site/flutter_service_worker.js", "site/icons/Icon-192.png", "site/icons/Icon-512.png", "site/icons/Icon-maskable-192.png", "site/icons/Icon-maskable-512.png", "index.html", "site/main.dart.js", "site/manifest.json", "sqlite3.wasm", "site/version.json"];
self.addEventListener('install', event => {
  event.waitUntil(caches.open(cacheName).then(cache => cache.addAll(files)));
});
self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const key of await caches.keys()) {
      if (key.startsWith(prefix) && key !== cacheName) await caches.delete(key);
    }
    await self.clients.claim();
  })());
});
self.addEventListener('fetch', event => {
  if (event.request.method !== 'GET' || new URL(event.request.url).origin !== location.origin) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const hit = await cache.match(event.request.mode === 'navigate' ? 'index.html' : event.request,
                                  {ignoreSearch: true});
    return hit || fetch(event.request);
  })());
});
