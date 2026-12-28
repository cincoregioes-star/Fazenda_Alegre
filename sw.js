/* App instalável: tenta a internet primeiro (atualizações chegam logo) e, sem internet, usa o que já foi aberto. */
const PRE = 'fazenda-', C = PRE + 'v1';
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith(PRE) && k !== C).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET' || r.headers.has('range') || new URL(r.url).origin !== location.origin) return;
  e.respondWith(fetch(r).then(x => { if (x.status === 200) { const c = x.clone(); e.waitUntil(caches.open(C).then(k => k.put(r, c)).catch(() => {})); } return x; })
    .catch(() => caches.open(C).then(k => k.match(r).then(m => m || k.match(r, { ignoreSearch: true })).then(m => m || Response.error()))));
});
