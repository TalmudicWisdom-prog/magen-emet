"""Generate a content-addressed offline cache from a finished Flutter web build."""
import hashlib
import json
from pathlib import Path
import sys

root = Path(sys.argv[1])
# The worker is a build artifact. Cache only resources the installed app uses.
files = sorted(p for p in root.rglob("*") if p.is_file() and
               p.name not in {"offline.js", ".last_build_id"} and
               p.suffix not in {".symbols", ".map"})
digest = hashlib.sha256()
paths = []
for path in files:
    name = path.relative_to(root).as_posix()
    paths.append(name)
    digest.update(name.encode())
    digest.update(path.read_bytes())

worker = """
const prefix = 'magen-emet:' + self.registration.scope + ':';
const cacheName = prefix + VERSION;
const files = FILES;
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
"""
(root / "offline.js").write_text(worker.replace("VERSION", json.dumps(digest.hexdigest()[:20]))
                                .replace("FILES", json.dumps(paths)))
index = root / "index.html"
register = "<script>if ('serviceWorker' in navigator) navigator.serviceWorker.register('offline.js');</script>"
if register not in index.read_text():
    index.write_text(index.read_text().replace("</body>", register + "\n</body>"))

