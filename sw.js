// 〈바닷속 한글 탐험〉 Service Worker — Network-First
// tools/deploy_web.sh 가 9b32913a 를 빌드 해시로 바꿔 build/web/sw.js 로 복사한다.
// 온라인이면 항상 서버에서 먼저 받아 오고(HTTP 캐시도 재검증), 오프라인일 때만 캐시를 쓴다.
// 빌드가 바뀌면 activate 에서 이전 빌드의 캐시(예전 Godot 캐시 포함)를 모두 지운다.
const BUILD = '9b32913a';
const CACHE = 'lh-' + BUILD;

// 설치 직후 오프라인이 되어도 열리도록 핵심 파일을 미리 저장 (방금 받은 파일이라 대부분 304 재검증)
const PRECACHE = ['index.html', 'index.js', 'index.wasm', 'index-9b32913a.pck', 'index.png', 'index.icon.png',
	'index.audio.worklet.js', 'index.audio.position.worklet.js'];

self.addEventListener('install', (event) => {
	self.skipWaiting();
	event.waitUntil((async () => {
		const cache = await caches.open(CACHE);
		await Promise.allSettled(PRECACHE.map(async (name) => {
			const url = new URL(name, self.registration.scope).href;
			const res = await fetch(url, { cache: 'no-cache', credentials: 'same-origin' });
			if (res.ok) {
				await cache.put(url, res);
			}
		}));
	})());
});

self.addEventListener('activate', (event) => {
	event.waitUntil((async () => {
		const keys = await caches.keys();
		await Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k)));
		await self.clients.claim();
	})());
});

function isNoCache(url) {
	// 버전 확인 파일과 SW 자신은 절대 캐시하지 않는다.
	return url.pathname.endsWith('/version.json') || url.pathname.endsWith('/sw.js');
}

async function networkFirst(request) {
	const url = new URL(request.url);
	const isNav = request.mode === 'navigate';
	let response;
	try {
		// cache:'no-cache' → 브라우저 HTTP 캐시가 있어도 서버에 재검증(ETag) 요청
		response = await fetch(request.url, {
			cache: isNoCache(url) ? 'no-store' : 'no-cache',
			credentials: 'same-origin',
			redirect: isNav ? 'manual' : 'follow',
		});
	} catch (err) {
		const cache = await caches.open(CACHE);
		const cached = await cache.match(request, { ignoreSearch: true })
			|| (isNav ? await cache.match(new URL('index.html', self.registration.scope).href) : undefined);
		if (cached) {
			return cached;
		}
		throw err;
	}
	if (response.ok && response.type === 'basic' && !isNoCache(url)) {
		const copy = response.clone();
		caches.open(CACHE).then(async (cache) => {
			// ?v= 쿼리는 무시하고 저장, 페이지 자체는 오프라인 대비 index.html 로 저장
			const key = isNav ? new URL('index.html', self.registration.scope).href : url.origin + url.pathname;
			const old = await cache.match(key);
			const etag = response.headers.get('etag');
			if (!old || !etag || old.headers.get('etag') !== etag) {
				await cache.put(key, copy);
			}
		}).catch(() => {});
	}
	return response;
}

self.addEventListener('fetch', (event) => {
	const request = event.request;
	if (request.method !== 'GET' || new URL(request.url).origin !== self.location.origin) {
		return;
	}
	event.respondWith(networkFirst(request));
});
