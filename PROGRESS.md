# PROGRESS — SweetTalk

## 프로젝트 개요
- AI 연인 대화·언어 연습 앱. 서버: `functions/api/chat.ts` (https://sweettalk.pages.dev/api/chat)
- **iOS는 `ios-native/` (SwiftUI, iOS 17+)**. 스킴 `SweetTalk`, `com.addvalue.sweettalk`, 팀 A7QB8PT33N, XcodeGen(`project.yml`)
- 웹(`src/`)·Android·`ios/`(옛 Capacitor)는 그대로 남아 있음

## 현재 상태
- 2026-12-11 네이티브 앱 1.0(2) 빌드·테스트(`swift test` 3개) 통과, 아이폰 16 Pro에 설치·실행(프로세스 확인).
- 화면 동작은 기기 확인 필요.
- 작업 트리에 이번 작업 전부터 있던 미커밋 변경(파일 권한 변경, 문의 이메일 수정, `instagram_ad/`)이 남아 있음.

## 다음 할 일
- [ ] 기기에서 동의→캐릭터 생성→대화·번역·신고·백업·알림 확인 (`ios-native/SweetTalk/Views/`)

## 주의사항 / 결정된 사항
- 대화 언어는 iOS 앱별 언어 설정을 따름(앱 내 선택 없음). 글꼴·글자 크기 설정은 Dynamic Type으로 대체.
- 백업 JSON은 웹 버전과 호환. 옛 Capacitor 앱의 localStorage 자동 이전은 없음.
- 문자열 키는 한국어 원문(`Resources/Localizable.xcstrings`). 새 문자열은 4개 언어를 함께 추가.
- 파일 추가 후 `cd ios-native && xcodegen generate`.
- 약관·처리방침은 `docs/*_<lang>.md`를 `SweetTalk/Legal/*.txt`로 복사해 번들함(수정 시 함께 갱신).

## 최근 세션 로그
- 2026-12-11 — SwiftUI 네이티브 앱 작성(HIG 적용), 아이폰 설치 / 기기 화면 확인 필요
