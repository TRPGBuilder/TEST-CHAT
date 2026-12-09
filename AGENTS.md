# 개발 환경 작업 지침

- 범용 Cloud 환경을 바꿀 때는 기존 런타임과 등록된 도구를 우선 사용한다. 환경 진입점은 `bash scripts/setup-cloud.sh`다.
- 앱 코드, 앱 의존성, 앱 테스트는 대상 프로젝트의 저장소와 지침을 따른다.
- 브라우저 검증에는 Playwright MCP를, 변경에 필요한 공식 문서 확인에는 Context7 MCP를 사용한다. GitHub와 Figma는 이미 연결된 플러그인을 사용한다.
- 공용 npm 의존성의 버전을 변경할 때는 `toolchain/package.json`과 잠금 파일을 함께 갱신한다. 변경 후 설치 스크립트를 두 번 실행해 중복 등록 여부를 확인한다.
