# Lean 함수형 프로그래밍

**Functional Programming in Lean** — 한국어 번역판

이 프로젝트는 David Thrane Christiansen이 집필한 『Functional Programming in Lean』의 한국어 번역 프로젝트이다.

한국어를 사용하는 독자들이 Lean의 프로그래밍 기능과 함수형 프로그래밍의 개념을 체계적으로 학습할 수 있도록 원서를 한국어로 번역하고 온라인 교재로 제공하는 것을 목적으로 한다.

## 원저작물

- 저자: David Thrane Christiansen
- 원서: https://lean-lang.org/functional_programming_in_lean/
- 원본 저장소: https://github.com/leanprover/fp-lean

## 한국어 번역판

- 번역자: [주니온 (@joonion)](https://github.com/joonion)
- 번역서: https://fp-lean-ko.joonion.com/
- 단축 주소: https://joonion.com/fp-lean-ko
- 번역본 저장소: https://github.com/joonion/fp-lean-ko

## 저작권 및 라이선스

원서 초판은 Microsoft Corporation이 2023년에 [크리에이티브 커먼즈 저작자표시 4.0 국제 라이선스(CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)로 공개했다. 이후 저자는 새 Lean 버전의 변경 사항을 반영하고 Verso를 사용하도록 원서를 개정했다. 자세한 변경 이력은 위 원본 저장소에서 확인할 수 있다.

> Copyright Microsoft Corporation 2023 and Lean FRO, LLC 2023–2026

한국어 번역 본문도 CC BY 4.0에 따라 공개한다. 라이선스 전문은 [LICENSE-ASSETS](LICENSE-ASSETS)에서 확인할 수 있다.

이 프로젝트는 독립적인 한국어 번역 프로젝트이며 Lean FRO의 공식 번역 프로젝트는 아니다.

## 로컬 빌드 및 미리보기

저장소 루트에서 다음 명령을 실행한다. 책의 예제 테스트용 C 코드를 컴파일할 때는 유닉스 계열의 `cc`와 POSIX 헤더가 필요하다.

```sh
cd book
lake exe fp-lean
lake exe verso-serve
```

빌드 결과는 `book/_out/html-multi`에 생성된다. 미리보기 서버가 출력한 주소(`http://localhost:8000`)를 브라우저에서 열면 책을 읽을 수 있다.

## 검색 메타데이터와 방문 통계

페이지별 한국어 검색 설명은 [descriptions.json](book/descriptions.json)에서 공개 경로를 키로 관리한다. 장이나 절을 추가하거나 경로를 바꾸면 설명도 함께 갱신한다. 저장소 루트에서 `./build.sh`를 실행하면 예제와 교재를 빌드하고, 실제 HTML의 제목·설명·대표 URL과 사이트맵을 검사한다.

교재 본문은 운영 호스트 `fp-lean-ko.joonion.com`에서만 공용 GTM 컨테이너 `GTM-MLPJL5VL`을 불러온다. GA4 웹 스트림과 태그 발동 조건은 GTM에서 관리한다. 검색·교차 참조·404 페이지는 측정 대상에서 제외한다.

## 번역 환경 및 생성형 AI 활용

이 온라인 교재는 Lean 4와 Verso를 활용하여 제작되었다. 한국어 번역은 ChatGPT와 Codex를 이용하여 번역하고 번역자가 감수하였다.
