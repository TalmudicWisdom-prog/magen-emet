
const prefix = 'magen-emet:' + self.registration.scope + ':';
const cacheName = prefix + "4d4310ce83dbbb67da44";
const files = ["assets/AssetManifest.bin", "assets/AssetManifest.bin.json", "assets/FontManifest.json", "assets/NOTICES", "assets/assets/art/folio.png", "assets/assets/content/modules.json", "assets/assets/content/starter.json", "assets/assets/fonts/NotoSans-Bold.ttf", "assets/assets/fonts/NotoSans-Regular.ttf", "assets/assets/fonts/NotoSansImperialAramaic-Regular.ttf", "assets/assets/fonts/NotoSerifDisplay-Italic.ttf", "assets/assets/fonts/NotoSerifDisplay-Regular.ttf", "assets/assets/fonts/NotoSerifHebrew-Regular.ttf", "assets/assets/fonts/Roboto-Regular.ttf", "assets/assets/licenses/Noto.txt", "assets/assets/licenses/Roboto.txt", "assets/assets/licenses/SQLite.txt", "assets/fonts/MaterialIcons-Regular.otf", "assets/packages/material_ui/shaders/ink_sparkle.frag", "assets/shaders/ink_sparkle.frag", "assets/shaders/stretch_effect.frag", "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm", "canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm", "canvaskit/skwasm.js", "canvaskit/skwasm.wasm", "canvaskit/skwasm_heavy.js", "canvaskit/skwasm_heavy.wasm", "canvaskit/webparagraph/canvaskit.js", "canvaskit/webparagraph/canvaskit.wasm", "canvaskit/wimp.js", "canvaskit/wimp.wasm", "favicon.png", "flutter.js", "flutter_bootstrap.js", "flutter_service_worker.js", "icons/Icon-192.png", "icons/Icon-512.png", "icons/Icon-maskable-192.png", "icons/Icon-maskable-512.png", "index.html", "main.dart.js", "manifest.json", "sqlite3.wasm", "version.json"];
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
