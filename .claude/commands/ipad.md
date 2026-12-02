---
description: Web(HTML5)으로 내보내고 HTTPS 로컬 서버를 띄워 같은 Wi-Fi의 아이패드 사파리에서 터치 테스트할 주소를 안내한다
---

〈바닷속 한글 탐험〉을 Web(HTML5)으로 내보내고, 같은 Wi-Fi의 아이패드 사파리에서 바로 터치 테스트할 수 있게 로컬 웹서버를 띄운다. 아래 단계를 순서대로 직접 실행하고, 끝나면 마지막 "안내" 형식으로 사용자에게 알려 준다. 사용자 응답은 한국어.

추가 요청: $ARGUMENTS

## 알아 둘 점 (왜 이렇게 하는가)

- Godot 4 Web 빌드는 **보안 컨텍스트(HTTPS 또는 localhost)** 에서만 실행된다. 아이패드는 `http://192.168.x.x`로 접속하면 "Secure Context" 오류가 나므로, **자체 서명 인증서로 HTTPS 서버**를 띄운다.
- 사파리 호환과 설정 단순화를 위해 **스레드 끈 빌드**(`variant/thread_support=false`, 템플릿 `web_nothreads_*.zip`)를 쓴다. 서버는 그래도 COOP/COEP 헤더를 보낸다.
- iPadOS는 인증서에 `subjectAltName`(접속 IP)과 `extendedKeyUsage=serverAuth`가 없으면 "계속 방문"조차 막으므로 둘 다 넣는다.
- `build/`와 `export_presets.cfg`는 `.gitignore` 대상이라 커밋하지 않는다.

변수: `G=~/Downloads/Godot.app/Contents/MacOS/Godot`, 버전 `4.7.2.stable`, 기본 포트 `8060`.

## 1. 내보내기 템플릿 확인

```bash
ls ~/Library/Application\ Support/Godot/export_templates/4.7.2.stable/web_nothreads_release.zip
```

없으면 **여기서 멈추고** 사용자에게 둘 중 하나를 고르게 한다 (다운로드는 사용자 허락 없이 하지 않는다):

- (권장) Godot 에디터에서 **편집기 → 내보내기 템플릿 관리 → 다운로드 및 설치**.
- Claude가 직접 설치: 먼저 `curl -sIL https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz | grep -i content-length`로 크기를 확인해 "파일명·출처(GitHub godotengine 공식 릴리스)·크기"를 알리고 허락을 받은 뒤, 내려받아 압축을 풀고(`.tpz`는 zip) 안의 `templates/*`를 `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`로 옮긴다.

## 2. Web 내보내기 프리셋 준비

프로젝트 루트에 `export_presets.cfg`가 없거나 `name="Web"` 프리셋이 없으면 아래 내용으로 만든다 (이미 있으면 Web 프리셋의 `variant/thread_support=false`만 확인).

```ini
[preset.0]

name="Web"
platform="Web"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="build/*"
export_path="build/web/index.html"
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/export_icon=true
html/custom_html_shell=""
html/head_include="<meta name=\"apple-mobile-web-app-capable\" content=\"yes\">"
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
html/experimental_virtual_keyboard=false
progressive_web_app/enabled=false
```

## 3. 검사 후 내보내기

```bash
$G --headless --path . --import
$G --headless --path . --quit-after 120
rm -rf build/web && mkdir -p build/web
$G --headless --path . --export-release "Web" build/web/index.html
ls build/web/index.html build/web/index.wasm build/web/index.pck
```

새로 클론한 직후 첫 `--import`의 폰트 오류 두 줄(`Error loading custom project font`, `No loader found … Galmuri11.ttf`)은 정상이다. 헤드리스 검사에서 엔진 배너 외 오류가 나오거나 내보내기가 실패하면 멈추고 원인을 설명한다 (CLAUDE.md의 "같은 에러 3회" 규칙 적용).

## 4. 로컬 IP와 인증서

```bash
IP=$(ipconfig getifaddr en0 || ipconfig getifaddr en1)
```

IP가 비어 있으면 Wi-Fi 연결을 확인하라고 안내하고 멈춘다. 인증서는 IP별로 만들어 재사용한다:

```bash
mkdir -p build/certs
[ -f "build/certs/$IP.pem" ] || openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 365 \
  -keyout "build/certs/$IP.key" -out "build/certs/$IP.pem" -subj "/CN=$IP" \
  -addext "subjectAltName=IP:$IP,IP:127.0.0.1,DNS:localhost" \
  -addext "extendedKeyUsage=serverAuth"
```

## 5. HTTPS 서버 실행

`build/serve_https.py`가 없으면 아래 내용으로 만든다:

```python
# 〈바닷속 한글 탐험〉 Web 빌드용 HTTPS 정적 서버 (python3 serve_https.py <웹폴더> <포트> <cert> <key>)
import http.server, ssl, sys, functools

root, port, cert, key = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]

class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map,
                      ".wasm": "application/wasm", ".pck": "application/octet-stream",
                      ".js": "application/javascript", ".html": "text/html"}

    def end_headers(self):
        # 스레드 빌드로 바꿔도 동작하도록 교차 출처 격리 헤더 + 개발 중 캐시 끄기
        self.send_header("Cross-Origin-Opener-Policy", "same-origin")
        self.send_header("Cross-Origin-Embedder-Policy", "require-corp")
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

httpd = http.server.ThreadingHTTPServer(("0.0.0.0", port), functools.partial(Handler, directory=root))
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert, key)
httpd.socket = ctx.wrap_socket(httpd.socket, server_side=True)
print(f"serving {root} on https://0.0.0.0:{port}", flush=True)
httpd.serve_forever()
```

포트 확인: `lsof -nP -iTCP:8060 -sTCP:LISTEN`. 이전 `/ipad`가 띄운 `serve_https.py`가 잡고 있으면 그 프로세스를 종료하고 재사용하고, 다른 프로그램이면 8061, 8062… 중 빈 포트를 쓴다.

서버는 **Bash의 `run_in_background`로** 띄운다 (대화가 이어져도 계속 실행):

```bash
python3 build/serve_https.py build/web $PORT "build/certs/$IP.pem" "build/certs/$IP.key"
```

이어서 `curl -sk -o /dev/null -w "%{http_code}" https://127.0.0.1:$PORT/index.html`이 `200`인지, `index.wasm`의 Content-Type이 `application/wasm`인지 확인한다.

## 6. 안내 (사용자에게 이 형식으로)

- **접속 주소**: `https://<IP>:<PORT>` (http 아님) — 아이패드와 맥이 **같은 Wi-Fi**여야 한다.
- **처음 접속 시 인증서 경고**: 사파리 "이 연결은 비공개 연결이 아닙니다" → **세부사항 보기 → 이 웹 사이트 방문 → 웹 사이트 방문**. 맥에서 "python3가 수신 연결을 허용하겠습니까?"가 뜨면 **허용**.
- **화면**: 가로 모드로 돌려서 테스트. 683×512 화면이 12.9인치(2732×2048)에 정확히 4배로 꽉 찬다. 주소창을 숨기려면 공유 → **홈 화면에 추가** 후 그 아이콘으로 실행.
- **소리**: iPadOS는 첫 터치 전에는 소리를 막는다. 무음 스위치/볼륨도 확인.
- **터치 테스트 체크리스트**: 바다 탭 이동, 물방울 방향 버튼 누르고 있기(누르는 동안만 유영), 버튼 위 탭이 이동으로 새지 않는지, 심해 진입 시 조명 전환, HUD 뱃지·미니맵 갱신.
- **다시 빌드**: 코드 수정 후 `/ipad`를 다시 실행하면 재내보내기 후 서버를 재시작한다. 사파리는 새로고침.
- **서버 종료**: "서버 꺼 줘"라고 하면 백그라운드 작업을 종료한다.
