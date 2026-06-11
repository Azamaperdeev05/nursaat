const CACHE_NAME = 'nursaat-cache-v1'; // Increment version on change
const APP_SHELL_URLS = [
  '/',
  '/index.html',
  '/index.tsx', // This will be the entry point for the module loader
  '/manifest.json'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      console.log('Service Worker: Caching App Shell');
      return cache.addAll(APP_SHELL_URLS);
    }).catch(error => {
        console.error("Failed to cache app shell:", error);
    })
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames.map((cacheName) => {
          if (cacheName !== CACHE_NAME) {
            console.log('Service Worker: Clearing old cache:', cacheName);
            return caches.delete(cacheName);
          }
        })
      );
    })
  );
  return self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  // We only cache GET requests.
  if (event.request.method !== 'GET') {
    return;
  }
  
  // Don't cache Gemini API calls. Let them always go to the network.
  if (event.request.url.includes('googleapis.com/v1beta/models')) {
    return; // Will fall back to default network behavior
  }
  
  // Stale-While-Revalidate strategy for all other GET requests.
  event.respondWith(
    caches.open(CACHE_NAME).then(async (cache) => {
      const cachedResponse = await cache.match(event.request);
      
      const networkFetch = fetch(event.request).then(networkResponse => {
        // Check if we received a valid response.
        if (networkResponse && networkResponse.status === 200) {
          cache.put(event.request, networkResponse.clone());
        }
        return networkResponse;
      }).catch(err => {
        // If network fetch fails, we must rely on the cache if it exists.
        console.warn(`Service Worker: Network fetch failed for ${event.request.url}.`, err);
        // If cachedResponse is also null, the request will fail, which is expected offline behavior for non-cached assets.
      });

      // Return cached response if available, otherwise wait for network.
      // This makes the app feel fast and provides offline access to previously visited pages.
      return cachedResponse || networkFetch;
    })
  );
});