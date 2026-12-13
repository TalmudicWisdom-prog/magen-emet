"""Generate the offline cache and optionally stage the main-branch Pages site."""
import argparse
import hashlib
import json
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("build", type=Path)
parser.add_argument("--pages", action="store_true",
                    help="Stage a /magen-emet/ build at the repository root")
args = parser.parse_args()
root = args.build
output = Path(__file__).resolve().parents[1] if args.pages else root
index = (root / "index.html").read_text()
register = "<script>if ('serviceWorker' in navigator) navigator.serviceWorker.register('offline.js');</script>"
if register not in index:
    index = index.replace("</body>", register + "\n</body>")

if args.pages:
    if '<base href="/magen-emet/">' not in index:
        parser.error("Build with --base-href /magen-emet/ before staging Pages")
    # Keep compiled files separate from Flutter's source assets. SQLite resolves
    # against the page URL and the worker must control that URL on offline reload.
    index = index.replace('href="/magen-emet/"', 'href="/magen-emet/site/"')
    index = index.replace("register('offline.js')", "register('../offline.js')")
    (output / ".nojekyll").touch()

# The worker is a build artifact. Cache only resources the installed app uses.
files = sorted(p for p in root.rglob("*") if p.is_file() and
               p.name not in {"offline.js", ".last_build_id", ".nojekyll"} and
               ".git" not in p.relative_to(root).parts and
               p.suffix not in {".symbols", ".map"})
digest = hashlib.sha256()
paths = []
for path in files:
    name = path.relative_to(root).as_posix()
    data = index.encode() if name == "index.html" else path.read_bytes()
    if args.pages:
        if name == "manifest.json":
            manifest = json.loads(data)
            manifest.update(start_url="../", scope="../")
            data = (json.dumps(manifest, indent=2, ensure_ascii=False) + "\n").encode()
        if name not in {"index.html", "sqlite3.wasm"}:
            name = "site/" + name
    if args.pages or name == "index.html":
        (output / name).parent.mkdir(parents=True, exist_ok=True)
        (output / name).write_bytes(data)
    paths.append(name)
    digest.update(name.encode())
    digest.update(data)

worker = """
const prefix = 'magen-emet:' + self.registration.scope + ':';
const cacheName = prefix + VERSION;
const files = FILES;
self.addEventListener('install', event => {
  // A new release can reuse paths even when the previous HTTP cache is fresh.
  const requests = files.map(path => new Request(path, {cache: 'reload'}));
  event.waitUntil(caches.open(cacheName).then(cache => cache.addAll(requests)));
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
    // PDF links are navigations too. Serve the actual file on offline opens.
    const hit = await cache.match(event.request, {ignoreSearch: true});
    if (!hit && event.request.mode === 'navigate' &&
        new URL(event.request.url).pathname === new URL(self.registration.scope).pathname) {
      return (await cache.match('index.html')) || fetch(event.request);
    }
    return hit || fetch(event.request);
  })());
});
"""
(output / "offline.js").write_text(
    worker.replace("VERSION", json.dumps(digest.hexdigest()[:20]))
    .replace("FILES", json.dumps(paths))
)
