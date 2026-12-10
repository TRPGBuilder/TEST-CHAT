# Codex Cloud 공용 개발 환경

`TEST-CHAT`은 여러 프로젝트에서 쓸 개발 도구를 준비하는 저장소입니다. 앱에 필요한 프레임워크, 데이터베이스, 패키지는 작업할 프로젝트에서 선택합니다.

**공용 개발 환경 구축 작업을 종료했습니다.** 기존 Cloud 인스턴스에서 공용 도구의 동작을 확인했습니다. 최신 게시 구성으로 시작한 신규 인스턴스의 자동 설치와 저장소 기준 인식은 첫 실전 프로젝트인 Portfolio Allocator에서 검증할 잔여 과제입니다.

| 도구 | 용도 |
| --- | --- |
| Git | 파일 변경 내역 확인과 버전 관리 |
| Node.js / npm | JavaScript 실행, 패키지 설치, 테스트 |
| Python / `.venv` / pip | Python 실행과 테스트, 프로젝트별 패키지 관리 |
| Playwright MCP / Chromium | 브라우저에서 화면과 사용자 동작 검사 |
| Context7 MCP | 라이브러리 공식 문서와 사용 예제 조회 |
| grammar-checker | 한국어 README, 안내 문구, 코드 주석 교정 |
| prd-to-onepager | 기획서에서 구현 범위, 미결정 사항, 수용 기준을 한 장으로 정리 |
| GitHub / Figma | 연결된 플러그인으로 저장소·이슈 또는 디자인 확인 |

## Cloud 환경 설정과 선택

Codex Cloud 환경 관리 화면에서 아래와 같이 연결합니다. Cloud가 새 작업에서 스크립트를 읽으려면 선택한 브랜치에 파일이 있어야 합니다.

1. Codex Cloud의 환경 설정에서 재사용할 환경을 열거나 새로 만듭니다.
2. `TRPGBuilder/TEST-CHAT`을 연결하고, 스크립트가 있는 브랜치를 선택합니다. 다른 프로젝트도 같은 환경에 연결할 수 있습니다. 이 저장소의 MCP 설정과 스킬은 저장소 범위에 적용됩니다. 다른 저장소에서 사용하려면 그 저장소에도 필요한 설정과 스킬을 추가합니다.
3. **설치 스크립트(Setup script)**에 아래를 넣습니다. 예시는 저장소가 `/workspace/TEST-CHAT`에 연결되는 경우입니다. 경로가 다르면 실제 체크아웃 경로를 사용하세요. 캐시된 환경에서 도구 점검을 다시 실행하고 싶다면 같은 명령을 **유지 관리 스크립트(Maintenance script)**에도 넣을 수 있습니다.
4. 설정을 저장합니다. 환경 설정 화면에 **Publish**가 표시되면 게시까지 완료해야 이후 작업에서 선택할 수 있습니다. 새 작업의 환경 목록에서 저장한 환경을 선택합니다.

```bash
bash /workspace/TEST-CHAT/scripts/setup-cloud.sh
```

설치 스크립트는 저장소의 `.venv`에 Python 가상환경을 만들고 `toolchain/node_modules`에 잠금 파일 기준으로 npm 패키지를 설치합니다. 홈 경로의 쓰기 가능 여부를 먼저 표시하며 사용자 설정에 쓰지 않습니다. 한 단계가 실패해도 실행 가능한 나머지 단계를 진행합니다. 설치 단계에 실패가 하나라도 있으면 요약을 출력한 뒤 종료 코드 `1`을 반환합니다. 모든 설치 단계가 성공하면 `0`을 반환합니다.

Playwright와 Context7 설정은 [프로젝트 설정 파일](.codex/config.toml)에 있습니다. Codex가 프로젝트 설정을 사용할 수 있도록 관리 UI나 신뢰 설정을 통해 프로젝트를 승인한 뒤, 저장소 루트에서 새 세션을 시작합니다. Context7을 쓰려면 Cloud 인터넷 정책에서 `mcp.context7.com`에 대한 접근을 허용해야 합니다. GitHub와 Figma는 연결된 플러그인을 사용합니다.

두 스킬의 원본은 [저장소의 `.agents/skills`](.agents/skills)에 있습니다. 새 Codex 세션에서 스킬 목록을 확인하고 `$grammar-checker README.md의 맞춤법만 확인해줘` 또는 `$prd-to-onepager 이 기획서를 구현과 검증을 위한 한 장으로 정리해줘`라고 요청합니다. 설치 스크립트의 파일 확인과 세션에서의 스킬 인식은 별도 확인입니다. [스킬 원본과 고정 버전](toolchain/skills/README.md) · [Codex Skills 공식 문서](https://developers.openai.com/codex/skills/)

[Codex Cloud 공식 환경 문서](https://developers.openai.com/codex/cloud/environments/) · [Codex MCP 설정 문서](https://developers.openai.com/codex/mcp/)

## 확인한 환경과 동작

2026년 12월 10일 기준으로 아래 결과는 이전에 수동 설치와 Playwright 등록을 수행한 인스턴스에서 확인했습니다. 최종 기능 검증에서는 설치나 설정을 변경하지 않았습니다.

| 항목 | 확인 내용 |
| --- | --- |
| Cloud 인스턴스 | `ccarenv_b64_Y2NhcmVudl84ZjA4ZDcyNTNhZTA4MTkxYmUxZTQzYmRkNDljNTczZA`가 재사용됐습니다. 시작 구성은 `cecfgver_8be407fe916081a1880ef7899d5902a8`, 최신 게시 구성은 `cecfgver_0b867422bb1481a195ce20a3d7ee7ca3`입니다. 검증 당시 인스턴스에는 구성 리비전 `2`와 `unrestricted` 네트워크 정책이 적용돼 있습니다. |
| 저장소와 `AGENTS.md` | `/workspace/TEST-CHAT`의 HEAD와 GitHub `main`에서 `ee84140df700d7d3d7e8ab0d82388d9b70e02e1e`를 확인했습니다. 저장소 루트의 `AGENTS.md`를 읽어 검증에 적용했고 내용이 HEAD와 일치했습니다. |
| Python과 npm | 저장소 가상환경에서 Python `3.12.14`와 pip `25.0.1`이 실행됐습니다. `@playwright/mcp@0.0.86`을 포함한 npm 패키지 3개의 버전과 설치 마커가 잠금 파일 및 매니페스트와 일치했습니다. |
| 공용 스킬 | 에이전트 목록에 등록된 `grammar-checker`로 “쓸수있어요. 잘 되요.”를 “쓸 수 있어요. 잘 돼요.”로 교정했고, `prd-to-onepager`로 중복 북마크 경고 예제를 요구사항, 수용 기준, 범위 제외, 미결정 사항으로 정리했습니다. 두 스킬의 활성 경로는 `~/.agents/skills`였습니다. |
| Playwright MCP | 승인된 Cloud 실행기에서 등록된 저장소 런처로 로컬 테스트 페이지를 열고 버튼을 클릭해 텍스트가 `Verified`로 바뀌는 것을 확인했습니다. `chrome://sandbox`는 Chromium 샌드박스가 활성 상태임을 보고했습니다. |
| Context7 MCP | Cloud 터미널에서 `mcp.context7.com`의 MCP 초기화, 라이브러리 검색, 문서 조회가 성공했습니다. 에이전트의 `resolve_library_id`와 `query_docs`로도 Playwright 클릭 및 `toHaveText()` 예제를 조회했습니다. |
| GitHub와 Figma | GitHub 커넥터의 사용자 조회와 `gh api user`가 동일한 계정을 반환했고, 원격 `main` 조회가 성공했습니다. Figma의 `whoami`가 인증 사용자와 플랜을 반환했습니다. |

## 장애 해결 이력

| 관측한 장애 | 조치와 확인 결과 |
| --- | --- |
| 읽기 전용 Codex 홈 | 기존 설치는 `~/.codex/.test-chat-setup.lock` 생성에서 `Errno 30`으로 중단됐습니다. 수정된 설치는 Python과 npm을 저장소 내부에 준비하고 프로젝트 MCP 설정과 저장소 스킬 파일을 확인합니다. |
| 설치 실패 후 종료 코드 `0` | 설치와 런타임 점검을 분리했습니다. 최초 설치와 재실행에서 `0`, npm 오류·잘못된 MCP 설정·잘못된 스킬 파일을 재현한 경우에 `1`을 확인했습니다. 재실행에서는 가상환경과 잠금 파일에 맞는 npm 패키지를 재사용했습니다. |
| 기존 Playwright 등록이 프로젝트 런처를 사용하지 않음 | 기존 인스턴스는 홈의 Playwright 등록을 읽고 있었습니다. 해당 항목만 공식 `codex mcp add` 명령으로 `scripts/run-playwright-mcp.sh`를 사용하도록 갱신했습니다. 새 프로젝트에서는 저장소의 `.codex/config.toml`이 실제로 로드되는지 확인해야 합니다. |
| Chromium Crashpad 및 SUID 오류 | 저장소 런처의 쓰기 가능한 상태 경로로 Crashpad 데이터베이스 오류가 사라졌습니다. 일반 작업 셸의 `nosuid` 마운트에서는 SUID 샌드박스 시작이 계속 실패했습니다. Chromium 샌드박스를 유지한 승인된 Cloud 실행기에서 실제 브라우저 조작을 검증했습니다. |
| Context7 프록시 `CONNECT 403` | 검증 당시 인스턴스에 적용된 네트워크 정책에서 Context7 요청이 HTTP `200`으로 성공했고, 에이전트의 문서 조회도 통과했습니다. 새 작업에서도 `mcp.context7.com`에 대한 접근이 필요합니다. |

## 잔여 과제 · Portfolio Allocator에서 신규 자동 적용 검증

1. 최신 게시 구성을 선택해 새 Cloud 작업을 시작합니다. **새 인스턴스 ID**, **시작 구성 버전**, **체크아웃 커밋**, **자동 설치 로그**를 기록합니다. 초기 설치 자체를 검증할 때는 캐시 재사용 여부도 확인합니다. [Cloud 환경과 캐시](https://developers.openai.com/codex/cloud/environments/#container-caching)
2. 수동 설치 전에 저장소의 Python 가상환경, npm 버전과 설치 마커, `AGENTS.md`, 에이전트의 스킬 인식 경로 및 MCP 등록을 점검합니다. 스킬은 저장소의 `.agents/skills`, Playwright는 신뢰가 승인된 프로젝트 설정의 런처를 사용해야 합니다.
3. 두 스킬에 예제를 입력하고, Playwright에서 로컬 페이지 버튼을 클릭해 텍스트 변화를 확인합니다. Context7으로 실제 문서를 조회하고 GitHub와 Figma의 읽기 호출도 확인합니다.
4. 최신 게시 구성으로 시작한 신규 인스턴스에서 위 항목이 수동 설치나 등록 없이 통과하면 잔여 과제를 완료합니다. 재사용된 인스턴스의 결과는 기능 확인으로 기록합니다.

`bash scripts/setup-cloud.sh --verify`는 설치 단계를 실행한 뒤 런타임 점검을 추가합니다. 자동 적용의 초기 증거를 수집한 후 별도 진단에 사용합니다. 프로젝트 MCP 설정이 로드되지 않거나 Context7 접근이 실패하면 이 모드는 `1`을 반환합니다.

## 새 프로젝트의 최소 구성

1. GitHub에서 원하는 소유자와 공개 범위를 확인한 뒤 별도 저장소를 생성합니다. [새 GitHub 저장소](https://github.com/new)
2. 새 저장소에 [프로젝트 문서 틀](PROJECT.template.md)을 `PROJECT.md`로 복사하고 프로젝트별 내용을 채웁니다. 공용 규칙은 `AGENTS.md`에서 가져오고, 프로젝트의 실행·테스트 명령은 기술 스택을 결정한 뒤 추가합니다.
3. 새 저장소 하나를 Cloud에 연결할 경우, 공용 도구를 그대로 쓰려면 `scripts/`, `toolchain/`의 추적 파일, `.codex/config.toml`, `.agents/skills/`, `.gitignore`를 상대 경로 그대로 가져옵니다. 앱 의존성 파일은 새 저장소에서 관리합니다.
4. 새 프로젝트의 Cloud 환경에서 실제 체크아웃 경로에 맞춰 **Setup script**를 지정합니다. 예를 들어 `/workspace/<저장소>/scripts/setup-cloud.sh`를 `bash`로 실행합니다. 해당 환경을 게시한 다음 새 작업에서 [자동 적용 점검](#잔여-과제--portfolio-allocator에서-신규-자동-적용-검증)을 진행합니다.

문서 틀에는 요구사항, 설계, 구현, 테스트, 검증 결과, 진행 상황을 한 곳에서 관리할 최소 항목만 둡니다. 공용 템플릿 개선은 실제 프로젝트에서 필요가 확인된 항목을 반영합니다.

### Portfolio Allocator의 bkit-codex 도입 계획

Portfolio Allocator에는 **bkit-codex를 우선 도입**합니다. 새 GitHub 저장소가 생성된 뒤 해당 프로젝트에만 설치합니다. TEST-CHAT의 설치 스크립트와 공용 Codex 설정은 그대로 사용합니다.

#### 설치 범위와 재현성

- 검토한 기준은 공식 저장소의 **1.0.1**, 커밋 `3a1d6407660c32a6721616c41161411341e92b43`입니다. 프로젝트 전용 설치 진입점에는 원격 주소와 전체 커밋 SHA를 기록하고, 설치 후 체크아웃한 SHA를 확인합니다. 같은 버전의 정상 설치는 재사용하고, 버전이 다르거나 수정된 사본이 있으면 오류를 표시해 검토합니다. [공식 저장소](https://github.com/ww-w-ai/bkit-codex/tree/3a1d6407660c32a6721616c41161411341e92b43)
- 공식 설치기는 프로젝트 안의 `.bkit-codex/`에 소스를 받아 Skills 링크와 `[mcp_servers.bkit]`을 추가합니다. 기본 브랜치 복제·갱신, `--force`에 의한 `AGENTS.md` 덮어쓰기, 재실행 시 설정 파일 전체에 적용되는 타임아웃 치환은 재현성과 기존 설정 보존에 영향을 줍니다. 프로젝트 전용 설치에서는 기존 `AGENTS.md`에 초기화와 PDCA에 필요한 지침만 병합하고, 기존 Playwright·Context7 설정과 두 스킬을 보존합니다. 검토한 bkit 스킬과 MCP 항목만 충돌 검사 후 추가합니다. [공식 설치 소스](https://github.com/ww-w-ai/bkit-codex/blob/3a1d6407660c32a6721616c41161411341e92b43/install.sh)
- bkit MCP는 프로젝트 루트를 기준으로 실행하고, 초기 등록은 선택 서버로 구성합니다. 이렇게 하면 bkit 시작 장애를 기록하는 동안 기존 도구로 작업할 수 있습니다. 설치와 검증은 프로젝트 폴더에서 진행하며 홈 설정과 공용 환경의 설치 단계는 그대로 둡니다. [Codex MCP 설정 문서](https://developers.openai.com/codex/mcp/)

#### 프로젝트에서 사용할 흐름

- 첫 구현은 작은 기능 단위로 나눕니다. 각 기능에 짧은 요구사항·수용 기준과 설계를 남기고, 구현 후 테스트 결과와 설계에서 벗어난 항목을 기록합니다. `PROJECT.md`는 프로젝트 범위, 주요 결정, 현재 상태와 상세 문서 링크를 유지합니다.
- 각 세션에서 `bkit_init`으로 프로젝트를 초기화하고, PDCA로 계획·설계·구현·검증·개선을 추적합니다. `bkit_get_status`로 다음 작업을 확인하고, `bkit_pdca_analyze`가 반환하는 지침과 양식에 따라 코드와 테스트 근거를 설계 항목에 대조합니다. 배분 계산의 수용 기준은 일치율과 별도로 테스트로 증명합니다. [PDCA 스킬](https://github.com/ww-w-ai/bkit-codex/blob/3a1d6407660c32a6721616c41161411341e92b43/.agents/skills/pdca/SKILL.md) · [일치 분석 도구 소스](https://github.com/ww-w-ai/bkit-codex/blob/3a1d6407660c32a6721616c41161411341e92b43/packages/mcp-server/src/tools/pdca-analyze.js)

#### Cloud 검증과 전환 기준

1. 새 프로젝트의 신규 Cloud 인스턴스에서 공용 환경의 자동 적용을 먼저 기록합니다. 프로젝트 전용 설치로 지정한 bkit 커밋이 재현되는지 확인한 뒤, 같은 설치를 다시 실행해 설정·스킬이 중복되지 않는지 점검합니다.
2. 새 Codex 세션에서 프로젝트의 스킬과 MCP 등록이 로드되는지 확인합니다. 실제로 `bkit_init`, `bkit_get_status`, PDCA 계획·설계, `bkit_pdca_analyze`를 호출해 응답과 `docs/.pdca-status.json` 갱신을 확인합니다. 세션을 다시 열었을 때 진행 상태가 이어지고 Playwright·Context7과 기존 두 스킬도 동작해야 합니다. [bkit MCP API](https://github.com/ww-w-ai/bkit-codex/blob/3a1d6407660c32a6721616c41161411341e92b43/docs/api/mcp-api.md)
3. Cloud에서 설치나 기능 호출이 재현되지 않거나 기존 도구를 방해하면 프로젝트의 bkit 통합만 비활성화합니다. 작성한 설계·분석·진행 기록은 보존하고 기존 Codex, `AGENTS.md`, Skills, `PROJECT.md`로 개발을 이어갑니다.

## 코드 실행과 테스트

아래 명령은 해당 프로젝트의 폴더에서 실행합니다. 파일명과 테스트 명령은 각 프로젝트 README를 기준으로 바꿉니다.

- **JavaScript** · `package-lock.json`이 있으면 `npm ci`로 의존성을 설치합니다. 예를 들어 `node app.js`로 실행하고, 프로젝트에 테스트 명령이 있으면 `npm test`를 실행합니다.
- **Python** · `python3 -m venv .venv`로 프로젝트 전용 환경을 만든 뒤 `source .venv/bin/activate`로 활성화합니다. 프로젝트에 `requirements.txt`가 있으면 `python -m pip install -r requirements.txt`를 실행합니다. `python app.py`로 실행하거나, 표준 테스트를 사용하는 프로젝트라면 `python -m unittest discover`로 확인합니다.
- **브라우저와 문서** · Codex 세션에 Playwright MCP로 테스트 페이지를 열어 화면을 확인하거나, Context7 MCP로 사용 중인 버전의 공식 문서를 조회해 달라고 요청합니다.

## 버전 관리와 확장

- 검증한 Cloud 런타임은 Git 2.56.1, Node.js 24.22.3, npm 11.19.1, Python 3.12.14, Chromium 156을 사용했습니다. 기본 도구는 Cloud에 이미 설치된 버전을 우선 사용합니다. 이 자동화에는 Node.js 20 이상과 Python 3.11 이상이 필요합니다. 특정 버전이 필요한 프로젝트는 Cloud의 런타임 선택이나 자체 버전 파일로 관리하세요.
- Playwright MCP는 `toolchain/package.json`에서 `0.0.86`으로 지정합니다. 하위 의존성은 같은 폴더의 `package-lock.json`으로 관리합니다. 버전을 바꿀 때 두 파일을 함께 갱신하고 설치와 페이지 열기를 확인하세요. Context7의 서버 버전은 서비스에서 관리합니다.
- 공용 MCP가 늘어나면 `.codex/config.toml`에 서버 설정을 추가하고, 로컬 npm 패키지라면 잠금 파일에도 기록합니다. Skills는 작업에 필요한 것만 환경이나 연결된 플러그인에 추가합니다. 언어와 라이브러리는 해당 프로젝트의 버전 파일과 설치 명령으로 관리하고, 여러 프로젝트에 공통으로 필요한 도구만 공용 스크립트에 추가합니다.

## 오류 대응

| 증상 | 확인할 곳 |
| --- | --- |
| 설치 스크립트를 찾을 수 없음 | 환경에 연결한 저장소, 체크아웃 경로, 선택한 브랜치에 파일이 있는지 확인합니다. |
| 기본 도구가 없거나 Chromium이 실행되지 않음 | 필요한 도구와 Chromium 샌드박스가 정상 구성된 Cloud 런타임을 선택합니다. |
| npm 설치 또는 Context7 조회가 실패함 | 설치 단계에서 설정된 npm 레지스트리에 접근 가능한지, 실행 단계에서 `mcp.context7.com` 연결이 허용되는지 확인합니다. 인증이 필요한 경우 Cloud 설정의 비밀 관리 기능을 사용합니다. |
| 프로젝트 MCP 설정이 로드되지 않음 | 새 세션의 작업 디렉터리가 이 저장소인지 확인하고 프로젝트 신뢰 상태와 관리 정책을 확인합니다. 사용자 설정에 같은 이름의 기존 서버가 있다면 세션이 프로젝트 런처를 선택했는지 확인합니다. |
| 공용 스킬이 표시되지 않음 | 저장소 루트에서 새 세션을 시작하고 `.agents/skills`가 체크아웃됐는지 확인합니다. 같은 이름의 스킬이 여러 범위에 있으면 세션에서 표시되는 스킬 경로를 확인합니다. |
| Codex CLI 모델 요청이 401로 실패함 | 새 작업에서 일반 Codex 응답이 가능한지와 CLI 인증 상태를 확인합니다. 스킬 목록 표시와 모델을 통한 스킬 실행은 각각 확인합니다. |
| 앱 실행 또는 테스트가 실패함 | 프로젝트 폴더와 활성 Python 가상환경을 확인한 뒤, 터미널의 첫 오류 메시지를 기준으로 해당 프로젝트의 실행 명령과 설치 상태를 점검합니다. |

설치 상태를 진단하려면 저장소 루트에서 `bash scripts/setup-cloud.sh --verify`를 실행합니다.
