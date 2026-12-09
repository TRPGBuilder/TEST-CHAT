# Codex Cloud 공용 개발 환경

`TEST-CHAT`은 여러 프로젝트에서 쓸 개발 도구를 준비하는 저장소입니다. 앱에 필요한 프레임워크, 데이터베이스, 패키지는 작업할 프로젝트에서 선택합니다.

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

아래는 관리 화면에 적용할 설정 초안입니다. 현재 저장소의 작업 파일을 검토한 뒤 원격에 반영하면 사용할 수 있습니다. Cloud가 새 작업에서 이 스크립트를 읽으려면 선택한 브랜치에 파일이 있어야 합니다.

1. Codex Cloud의 환경 설정에서 재사용할 환경을 열거나 새로 만듭니다.
2. `TRPGBuilder/TEST-CHAT`을 연결하고, 스크립트가 있는 브랜치를 선택합니다. 다른 프로젝트는 해당 환경에 함께 연결할 수 있습니다. 저장소가 하나만 연결되는 환경이라면 이 저장소의 공용 설정 파일을 대상 저장소에 복사한 뒤 아래 명령에서 경로를 맞춥니다.
3. **설치 스크립트(Setup script)**에 아래를 넣습니다. 예시는 저장소가 `/workspace/TEST-CHAT`에 연결되는 경우입니다. 경로가 다르면 실제 체크아웃 경로를 사용하세요. 캐시된 환경에서 도구 점검을 다시 실행하고 싶다면 같은 명령을 **유지 관리 스크립트(Maintenance script)**에도 넣을 수 있습니다.
4. 설정을 저장합니다. 환경 설정 화면에 **Publish**가 표시되면 게시까지 완료해야 이후 작업에서 선택할 수 있습니다. 새 작업의 환경 목록에서 저장한 환경을 선택합니다.

```bash
bash /workspace/TEST-CHAT/scripts/setup-cloud.sh
```

설치 스크립트는 기본 도구와 가상환경을 점검하고, 잠금 파일에 기록된 Playwright MCP를 준비합니다. Context7은 원격 MCP 주소를 사용합니다. 두 서버는 Codex CLI의 사용자 설정에 추가되며, 이미 호환되는 등록은 재사용합니다. 스크립트가 설정을 적용한 후 시작한 CLI에서 `codex mcp list`로 확인할 수 있습니다. GitHub와 Figma는 이미 연결된 플러그인을 사용합니다.

공용 스킬 두 개도 같은 설치 스크립트에서 `~/.agents/skills`에 설치됩니다. 새 Codex 세션에서 `$grammar-checker README.md의 맞춤법만 확인해줘` 또는 `$prd-to-onepager 이 기획서를 구현과 검증을 위한 한 장으로 정리해줘`라고 요청하면 됩니다. 스킬만 다시 적용하려면 저장소에서 `bash scripts/setup-skills.sh`를 실행하세요. [스킬 원본과 고정 버전](toolchain/skills/README.md) · [Codex Skills 공식 문서](https://developers.openai.com/codex/skills/)

[Codex Cloud 공식 환경 문서](https://developers.openai.com/codex/cloud/environments/) · [Codex MCP 설정 문서](https://developers.openai.com/codex/mcp/)

## 새 Cloud 작업에서 확인하는 순서

1. 저장하거나 게시한 환경을 선택해 새 Cloud 작업을 엽니다. 설치 로그와 사용한 환경 버전, 체크아웃한 브랜치 및 커밋을 확인합니다.
2. 터미널에서 `codex mcp list`를 확인하고, Codex의 스킬 목록에서 `grammar-checker`와 `prd-to-onepager`를 찾습니다. 자동 적용 상태를 확인하려면 이 점검을 수동 설치 전에 진행합니다.
3. 아래 요청을 새 작업에 붙여 넣습니다. 검사 뒤에만 필요에 따라 `bash scripts/setup-cloud.sh`를 두 번 실행해 재실행 시 설치가 중복되거나 설정이 달라지는지 확인합니다.

> 이 새 작업에 자동 적용된 환경을 검증해줘. 먼저 설치 로그와 체크아웃 커밋을 확인하고, 도구를 수동 설치하기 전의 상태를 기록해줘. 임시 폴더에서 Git과 Python 가상환경, pip와 npm의 로컬 패키지 설치, Python·Node.js 실행과 자동 테스트, 오류 메시지 확인을 점검해줘. Playwright MCP로 로컬 테스트 페이지를 열고 버튼을 눌러 텍스트가 바뀌는지 확인하고, Context7 MCP로 Playwright 공식 문서를 찾아줘. GitHub와 Figma에서는 읽기 기능만 확인해줘. `$grammar-checker`로 “이 기능을 쓸수있어요. 잘 되요.”를 교정하고, `$prd-to-onepager`로 “관리자가 중복 북마크를 추가하면 경고를 표시한다. 자동 삭제는 범위 밖이고, 경고 문구는 미정이다.”를 요구사항과 검증 기준이 있는 한 장으로 정리해줘. 다른 작업의 검증 결과는 인용하지 말고, 이 작업에서 확인한 항목과 차단된 항목을 각각 보고해줘. 임시 파일과 테스트 서버를 정리하고 커밋·푸시·PR 생성은 하지 마.

## 코드 실행과 테스트

아래 명령은 해당 프로젝트의 폴더에서 실행합니다. 파일명과 테스트 명령은 각 프로젝트 README를 기준으로 바꿉니다.

- **JavaScript** · `package-lock.json`이 있으면 `npm ci`로 의존성을 설치합니다. 예를 들어 `node app.js`로 실행하고, 프로젝트에 테스트 명령이 있으면 `npm test`를 실행합니다.
- **Python** · `python3 -m venv .venv`로 프로젝트 전용 환경을 만든 뒤 `source .venv/bin/activate`로 활성화합니다. 프로젝트에 `requirements.txt`가 있으면 `python -m pip install -r requirements.txt`를 실행합니다. `python app.py`로 실행하거나, 표준 테스트를 사용하는 프로젝트라면 `python -m unittest discover`로 확인합니다.
- **브라우저와 문서** · Codex 세션에 Playwright MCP로 테스트 페이지를 열어 화면을 확인하거나, Context7 MCP로 사용 중인 버전의 공식 문서를 조회해 달라고 요청합니다.

## 버전 관리와 확장

- 현재 Cloud에서 Git 2.52.0, Node.js 24.19.0, npm 11.9.0, Python 3.12.14, Chromium 154를 확인했습니다. 기본 도구는 Cloud에 이미 설치된 버전을 우선 사용합니다. 이 자동화에는 Node.js 20 이상과 Python 3.11 이상이 필요합니다. 특정 버전이 필요한 프로젝트는 Cloud의 런타임 선택이나 자체 버전 파일로 관리하세요.
- Playwright MCP는 `toolchain/package.json`에서 `0.0.86`으로 지정합니다. 하위 의존성은 같은 폴더의 `package-lock.json`으로 관리합니다. 버전을 바꿀 때 두 파일을 함께 갱신하고 설치와 페이지 열기를 확인하세요. Context7의 서버 버전은 서비스에서 관리합니다.
- 공용 MCP가 늘어나면 `scripts/setup-mcp.py`에 서버 설정을 추가하고, 로컬 npm 패키지라면 잠금 파일에도 기록합니다. Skills는 작업에 필요한 것만 환경이나 연결된 플러그인에 추가합니다. 언어와 라이브러리는 해당 프로젝트의 버전 파일과 설치 명령으로 관리하고, 여러 프로젝트에 공통으로 필요한 도구만 공용 스크립트에 추가합니다.

## 오류 대응

| 증상 | 확인할 곳 |
| --- | --- |
| 설치 스크립트를 찾을 수 없음 | 환경에 연결한 저장소, 체크아웃 경로, 선택한 브랜치에 파일이 있는지 확인합니다. |
| 기본 도구 또는 Chromium이 없음 | 필요한 런타임을 포함한 Cloud 이미지를 선택합니다. Cloud 패키지 설치 도구가 제공되는 환경에서는 스크립트가 부족한 패키지 설치를 시도합니다. |
| npm 설치 또는 Context7 조회가 실패함 | 설치 단계에서 설정된 npm 레지스트리에 접근 가능한지, 실행 단계에서 `mcp.context7.com` 연결이 허용되는지 확인합니다. 인증이 필요한 경우 Cloud 설정의 비밀 관리 기능을 사용합니다. |
| MCP 설정 충돌 | `codex mcp list`와 `CODEX_HOME` 아래의 `config.toml`을 확인합니다. `CODEX_HOME`을 지정하지 않았다면 기본 위치는 `~/.codex/config.toml`입니다. 같은 이름에 다른 설정이 있으면 스크립트가 중단하므로 사용할 설정을 검토한 뒤 다시 실행합니다. |
| 공용 스킬이 표시되지 않거나 설치가 중단됨 | 새 Codex 세션을 열고 `~/.agents/skills`를 확인합니다. 같은 이름의 다른 사본이 있으면 두 사본을 비교해 사용할 버전을 정한 뒤 설치를 다시 실행합니다. |
| Codex CLI 모델 요청이 401로 실패함 | 새 작업에서 일반 Codex 응답이 가능한지와 CLI 인증 상태를 확인합니다. 스킬 목록 표시와 모델을 통한 스킬 실행은 각각 확인합니다. |
| 앱 실행 또는 테스트가 실패함 | 프로젝트 폴더와 활성 Python 가상환경을 확인한 뒤, 터미널의 첫 오류 메시지를 기준으로 해당 프로젝트의 실행 명령과 설치 상태를 점검합니다. |

현재 작업에서 설정을 다시 확인하려면 저장소 루트에서 `bash scripts/setup-cloud.sh`를 실행합니다.
