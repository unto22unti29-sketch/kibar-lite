/* KIBAR Petugas PWA — network-only shell worker.
   Deliberately does not cache authenticated pages, API responses, or user data. */
const KIBAR_PWA_CACHE = 'kibar-petugas-shell-v1';
self.addEventListener('install', event => {
  self.skipWaiting();
});
self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(key => key.startsWith('kibar-petugas-') && key !== KIBAR_PWA_CACHE).map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});
self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;
  // Network-only: keep login, sessions, dashboard counts, and operational data fresh.
  event.respondWith(fetch(request));
});
