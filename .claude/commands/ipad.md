---
description: Web(HTML5)으로 내보내고 HTTPS 로컬 서버를 띄워 같은 Wi-Fi의 아이패드 사파리에서 터치 테스트할 주소를 안내한다
---

〈바닷속 한글 탐험〉을 Web(HTML5)으로 내보내고, 같은 Wi-Fi의 아이패드 사파리에서 바로 터치 테스트할 수 있게 로컬 웹서버를 띄운다. 아래 단계를 순서대로 직접 실행하고, 끝나면 마지막 "안내" 형식으로 사용자에게 알려 준다. 사용자 응답은 한국어.

추가 요청: $ARGUMENTS

## 알아 둘 점 (왜 이렇게 하는가)

- Godot 4 Web 빌드는 **보안 컨텍스트(HTTPS 또는 localhost)** 에서만 실행된다. 아이패드는 `http://192.168.x.x`로 접속하면 "Secure Context" 오류가 나므로, **자체 서명 인증서로 HTTPS 서버**를 띄운다.
- 사파리 호환과 설정 단순화를 위해 **스레드 끈 빌드**(`variant/thread_support=false`, 템플릿 `web_nothreads_*.zip`)를 쓴다. 서버는 그래도 COOP/COEP 헤더를 보낸다.
- 자체 서명 인증서의 "계속 방문" 경로는 iPad에 따라 막히거나 찾기 어렵다. 그래서 **이 맥 전용 로컬 CA**(`build/certs/ca.pem`)로 서버 인증서를 서명하고, iPad에는 CA를 **한 번만** 신뢰 등록한다. 이후엔 경고 없이 접속된다.
- 로컬 CA는 사설 IP 대역(192.168/10/172.16)·127.0.0.1·localhost 에만 쓸 수 있게 `nameConstraints`를 건다. 개인 키(`*.key`)는 절대 서빙 폴더에 두지 않는다.
- iPadOS는 서버 인증서에 `subjectAltName`(접속 IP)·`extendedKeyUsage=serverAuth`·유효기간 825일 이하를 요구한다.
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
exclude_filter="build/*, web/*, tools/*"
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
html/custom_html_shell="res://web/shell.html"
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

IP가 비어 있으면 Wi-Fi 연결을 확인하라고 안내하고 멈춘다.

로컬 CA는 한 번만 만들고 계속 재사용한다 (새로 만들면 iPad에 다시 신뢰 등록해야 하므로 **기존 `ca.pem`/`ca.key`를 지우지 말 것**):

```bash
mkdir -p build/certs && cd build/certs
[ -f ca.pem ] || openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 825 -keyout ca.key -out ca.pem \
  -subj "/CN=Language Hunter Dev CA" \
  -addext "basicConstraints=critical,CA:TRUE,pathlen:0" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -addext "nameConstraints=critical,permitted;IP:192.168.0.0/255.255.0.0,permitted;IP:10.0.0.0/255.0.0.0,permitted;IP:172.16.0.0/255.240.0.0,permitted;IP:127.0.0.0/255.0.0.0,permitted;DNS:localhost"
```

서버 인증서는 IP별로 CA가 서명해 재사용한다 (`$IP-ca.pem`이 없을 때만):

```bash
if [ ! -f "$IP-ca.pem" ]; then
  openssl req -newkey rsa:2048 -nodes -sha256 -keyout "$IP-ca.key" -out "$IP.csr" -subj "/CN=$IP"
  printf "basicConstraints=CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\nsubjectAltName=IP:$IP,IP:127.0.0.1,DNS:localhost\n" > "$IP.ext"
  openssl x509 -req -in "$IP.csr" -CA ca.pem -CAkey ca.key -CAcreateserial -days 365 -sha256 -extfile "$IP.ext" -out "$IP-ca.pem"
  rm -f "$IP.csr" "$IP.ext"
fi
security verify-cert -c "$IP-ca.pem" -r ca.pem -p ssl -s "$IP"   # iPadOS와 같은 Apple 신뢰 엔진으로 검증 (exit 0 이어야 함)
cd ../..
```

iPad가 CA를 받아 갈 수 있게 **공개 인증서만** 별도 폴더에 둔다:

```bash
rm -rf build/ca_public && mkdir -p build/ca_public && cp build/certs/ca.pem build/ca_public/ca.crt
```

## 5. HTTPS 서버 실행

`build/serve_https.py`가 없거나 아래와 다르면 이 내용으로 만든다 (접속 시도·TLS 실패를 로그로 남긴다):

```python
# 〈바닷속 한글 탐험〉 Web 빌드용 HTTPS 정적 서버 (python3 serve_https.py <웹폴더> <포트> <cert> <key>)
# 접속 시도와 인증서(TLS) 핸드셰이크 실패를 모두 로그로 남겨, 아이패드 접속 문제를 진단할 수 있게 한다.
import http.server, ssl, sys, functools

root, port, cert, key = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert, key)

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

class Server(http.server.ThreadingHTTPServer):
    def get_request(self):
        sock, addr = self.socket.accept()
        print(f"[연결 시도] {addr[0]}", flush=True)
        try:
            return ctx.wrap_socket(sock, server_side=True), addr
        except (ssl.SSLError, OSError) as e:
            # 아이패드가 인증서를 믿지 않으면 여기로 온다 (CA 신뢰 등록 확인)
            print(f"[TLS 실패] {addr[0]}: {getattr(e, 'reason', e)}", flush=True)
            sock.close()
            raise

httpd = Server(("0.0.0.0", port), functools.partial(Handler, directory=root))
print(f"serving {root} on https://0.0.0.0:{port}", flush=True)
httpd.serve_forever()
```

포트 확인: `lsof -nP -iTCP:8060 -sTCP:LISTEN`(게임), `lsof -nP -iTCP:8061 -sTCP:LISTEN`(CA 배포). 이전 `/ipad`가 띄운 서버가 잡고 있으면 그 프로세스를 종료하고 재사용하고, 다른 프로그램이면 8061, 8062… 중 빈 포트를 쓴다.

서버는 **Bash의 `run_in_background`로** 띄운다 (대화가 이어져도 계속 실행):

```bash
python3 build/serve_https.py build/web $PORT "build/certs/$IP-ca.pem" "build/certs/$IP-ca.key"
```

CA 배포용 HTTP 서버(공개 인증서 폴더만 서빙)도 `run_in_background`로 띄운다:

```bash
python3 -c "
import http.server, functools
class H(http.server.SimpleHTTPRequestHandler):
    extensions_map = {'.crt': 'application/x-x509-ca-cert', '': 'application/octet-stream'}
http.server.ThreadingHTTPServer(('0.0.0.0', 8061), functools.partial(H, directory='build/ca_public')).serve_forever()
"
```

이어서 `curl -s --cacert build/certs/ca.pem -o /dev/null -w "%{http_code}" https://$IP:$PORT/index.html`이 `200`인지(신뢰 체인까지 확인), `http://$IP:8061/ca.key`가 `404`인지, `index.wasm`의 Content-Type이 `application/wasm`인지 확인한다.

## 6. 안내 (사용자에게 이 형식으로)

- **접속 주소**: `https://<IP>:<PORT>` (http 아님) — 아이패드와 맥이 **같은 Wi-Fi**여야 한다.
- **아이패드 최초 1회 — 인증서 신뢰 등록** (이미 했다면 생략):
  1. 아이패드 사파리에서 `http://<IP>:8061/ca.crt` 접속 → "구성 프로파일을 다운로드하려고 합니다" → **허용**.
  2. **설정** 앱 → 상단 **프로파일이 다운로드됨** → **설치** (기기 암호) → **설치** → **완료**.
  3. **설정 → 일반 → 정보 → (맨 아래) 인증서 신뢰 설정** → **Language Hunter Dev CA** 스위치 켜기 → **계속**.
  - 테스트를 끝낼 땐 설정 → 일반 → VPN 및 기기 관리 에서 이 프로파일을 지우면 된다.
- 맥에서 "python3가 수신 연결을 허용하겠습니까?"가 뜨면 **허용**.
- **화면**: 가로 모드로 돌려서 테스트. 683×512 화면이 12.9인치(2732×2048)에 정확히 4배로 꽉 찬다. 주소창을 숨기려면 공유 → **홈 화면에 추가** 후 그 아이콘으로 실행.
- **소리**: iPadOS는 첫 터치 전에는 소리를 막는다. 무음 스위치/볼륨도 확인.
- **터치 테스트 체크리스트**: 바다 짧게 탭 이동, 빈 바다 꾹 누르기·끌기(손가락 쪽으로 계속 유영, 화면 가장자리를 누르고 있으면 계속 스크롤), 손가락 바로 밑에서 캐릭터가 떨지 않는지, 글자 생물 터치 → 자동 작살/뜰채, 버튼 위 탭이 이동으로 새지 않는지, HUD 뱃지·미니맵 갱신 (심해 조명은 확장팩 잠금이라 꺼져 있는 게 정상).
- **다시 빌드**: 코드 수정 후 `/ipad`를 다시 실행하면 재내보내기 후 서버를 재시작한다. 사파리는 새로고침.
- **서버 종료**: "서버 꺼 줘"라고 하면 백그라운드 작업을 종료한다.
