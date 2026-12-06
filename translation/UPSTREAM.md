# UPSTREAM.md

## Git 브랜치 운영 전략

- `upstream/master`: 원본 저장소의 개발 브랜치
- `master`: 원본과 동일한 상태를 유지하는 브랜치
- `korean`: 한국어 번역, 공개, 사이트 배포 브랜치
- `translate/*`: 번역 작업 브랜치
- `feature/*`: 한국어 버전의 확장 기능 브랜치

## 번역 시작 기준 커밋: translation-base

```
$ git rev-parse HEAD
5c905a946bcaefd4b3d33248501e39f03e6edf3e
$ git rev-parse translation-base
5c905a946bcaefd4b3d33248501e39f03e6edf3e
```

## 동기화 방향과 PR 대상

- `upstream/master`의 변경은 `master`에 fast-forward로 반영하고, `master`를 `korean`에 병합한다.
- `translate/*`와 `feature/*`는 `korean`에서 분기하고, PR 대상도 `korean`으로 지정한다.

