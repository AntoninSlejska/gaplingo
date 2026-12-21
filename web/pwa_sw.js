'use strict';

const BUILD_ID = new URL(self.location.href).searchParams.get('v') || 'default';
const CACHE_PREFIX = 'gaplingo-pwa-';
const CACHE_NAME = CACHE_PREFIX + BUILD_ID;
const CANVASKIT_CACHE = 'gaplingo-canvaskit-v1';
const SCOPE_URL = new URL('./', self.registration.scope);
const SCOPE_PATH = SCOPE_URL.pathname;

const BOOTSTRAP_PATH =
  BUILD_ID === 'default'
    ? 'flutter_bootstrap.js'
    : 'flutter_bootstrap.js?v=' + encodeURIComponent(BUILD_ID);
const MAIN_JS_PATH =
  BUILD_ID === 'default'
    ? 'main.dart.js'
    : 'main.dart.js?v=' + encodeURIComponent(BUILD_ID);

const REQUIRED_PRECACHE_PATHS = [
  './',
  'index.html',
  'manifest.json',
  'favicon.png',
  BOOTSTRAP_PATH,
  MAIN_JS_PATH,
  'drift_worker.js',
  'sqlite3.wasm',
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
  'assets/assets/language_packs/de.json',
  'assets/assets/language_packs/en.json',
  'assets/assets/starter_corpus/de_starter.json',
  'assets/assets/starter_corpus/en_starter.json',
];

function isCacheableResponse(response) {
  return Boolean(response && response.ok && !response.redirected);
}

async function precachePaths(cache, paths) {
  await Promise.all(
    paths.map(async (relativePath) => {
      const targetUrl = new URL(relativePath, SCOPE_URL).toString();
      const response = await fetch(targetUrl, {
        cache: 'reload',
        credentials: 'same-origin',
      });
      if (!isCacheableResponse(response)) {
        throw new Error('Failed to precache ' + relativePath);
      }
      await cache.put(targetUrl, response);
    })
  );
}

async function precacheFontsFromManifest(cache) {
  const manifestUrl = new URL('assets/FontManifest.json', SCOPE_URL).toString();
  const manifestResponse = await cache.match(manifestUrl);
  if (!manifestResponse) {
    throw new Error('Missing cached assets/FontManifest.json');
  }
  const families = await manifestResponse.json();
  if (!Array.isArray(families)) {
    throw new Error('Invalid FontManifest.json format');
  }
  const fontPaths = new Set();
  for (const family of families) {
    if (!family || !Array.isArray(family.fonts)) continue;
    for (const font of family.fonts) {
      if (font && typeof font.asset === 'string' && font.asset.length > 0) {
        const assetPath = font.asset.replace(/^\/+/, '');
        fontPaths.add('assets/' + assetPath);
      }
    }
  }
  if (fontPaths.size > 0) {
    await precachePaths(cache, Array.from(fontPaths));
  }
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      try {
        const cache = await caches.open(CACHE_NAME);
        await precachePaths(cache, REQUIRED_PRECACHE_PATHS);
        await precacheFontsFromManifest(cache);
        await self.skipWaiting();
      } catch (err) {
        await caches.delete(CACHE_NAME).catch(() => {});
        throw err;
      }
    })()
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((key) => key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      );
      await self.clients.claim();
    })()
  );
});

self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'SKIP_WAITING') {
    self.skipWaiting();
  }
});

async function handleDocumentNavigation(request) {
  const cache = await caches.open(CACHE_NAME);
  try {
    const response =
      request.mode === 'navigate'
        ? await fetch(request.url, {
            cache: 'no-cache',
            credentials: 'same-origin',
            redirect: 'manual',
          })
        : await fetch(request, {
            cache: 'no-cache',
            credentials: 'same-origin',
          });
    if (isCacheableResponse(response)) {
      const scopeDocUrl = SCOPE_URL.toString();
      const indexUrl = new URL('index.html', SCOPE_URL).toString();
      await Promise.all([
        cache.put(scopeDocUrl, response.clone()),
        cache.put(indexUrl, response.clone()),
      ]);
    }
    return response;
  } catch (_) {
    const cached =
      (await cache.match(request)) ||
      (await cache.match(SCOPE_URL.toString())) ||
      (await cache.match(new URL('index.html', SCOPE_URL).toString()));
    if (cached) return cached;
    return Response.error();
  }
}

async function handleNetworkFirst(request, cacheName) {
  const cache = await caches.open(cacheName);
  try {
    const response = await fetch(request, {
      cache: 'no-cache',
      credentials: 'same-origin',
    });
    if (isCacheableResponse(response)) {
      await cache.put(request, response.clone());
    }
    return response;
  } catch (_) {
    const cached = await cache.match(request);
    if (cached) return cached;
    return Response.error();
  }
}

async function handleCacheFirst(request, cacheName, fetchInit) {
  const cache = await caches.open(cacheName);
  const cached = await cache.match(request);
  if (cached) return cached;

  const response = await fetch(request, fetchInit);
  if (isCacheableResponse(response)) {
    await cache.put(request, response.clone());
  }
  return response;
}

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.searchParams.has('_gaplingo_update_check')) {
    return;
  }

  if (
    url.origin === 'https://www.gstatic.com' &&
    url.pathname.startsWith('/flutter-canvaskit/')
  ) {
    event.respondWith(handleCacheFirst(request, CANVASKIT_CACHE));
    return;
  }

  if (url.origin !== self.location.origin) {
    return;
  }

  if (!url.pathname.startsWith(SCOPE_PATH)) {
    return;
  }

  const relativePath = url.pathname.slice(SCOPE_PATH.length);
  if (relativePath === 'share-target' || relativePath === 'share-target/') {
    const params = new URLSearchParams();
    const sharedUrl = url.searchParams.get('url');
    const sharedTitle = url.searchParams.get('title');
    const sharedText = url.searchParams.get('text');
    if (sharedUrl && sharedUrl.trim().length > 0) {
      params.set('url', sharedUrl.trim());
    }
    if (sharedTitle && sharedTitle.trim().length > 0) {
      params.set('title', sharedTitle.trim());
    }
    if (sharedText && sharedText.trim().length > 0) {
      params.set('text', sharedText.trim());
    }
    params.set('autoFetch', '1');
    const target = new URL('./#/import-text?' + params.toString(), SCOPE_URL).toString();
    event.respondWith(Response.redirect(target, 303));
    return;
  }

  if (
    request.mode === 'navigate' ||
    relativePath === '' ||
    relativePath === 'index.html'
  ) {
    event.respondWith(handleDocumentNavigation(request));
    return;
  }

  if (relativePath === 'version.json' || relativePath === 'manifest.json') {
    event.respondWith(handleNetworkFirst(request, CACHE_NAME));
    return;
  }

  if (
    url.searchParams.has('v') ||
    /^main\.dart\.[A-Za-z0-9_-]+\.js$/.test(relativePath)
  ) {
    event.respondWith(
      handleCacheFirst(request, CACHE_NAME, { credentials: 'same-origin' })
    );
    return;
  }

  event.respondWith(
    handleCacheFirst(request, CACHE_NAME, {
      cache: 'no-cache',
      credentials: 'same-origin',
    })
  );
});
