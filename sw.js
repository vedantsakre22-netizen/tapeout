// Keeps the whole app on the device. A new version loads in the background and shows at the next opening.
const V = 'tapeout-de67e08d08', FILES = ["./", "app.js", "diagrams.js", "icon-180.png", "icon-192.png", "icon-512.png", "index.html", "instrument-sans.woff2", "jetbrains-mono.woff2", "lessons.json", "manifest.webmanifest", "units.json"];
self.addEventListener('install', e => e.waitUntil(caches.open(V).then(c => c.addAll(FILES.map(f => new Request(f, { cache: 'reload' })))).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith('tapeout-') && k !== V).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET' || new URL(e.request.url).origin !== location.origin) return;
  e.respondWith(caches.open(V).then(async c => (await c.match(e.request, { ignoreSearch: true })) || (e.request.mode === 'navigate' && await c.match('./')) || fetch(e.request)));
});
