# PROGRESS — SweetTalk

## 프로젝트 개요
- AI 연인 대화·언어 연습 앱. 서버: `functions/api/chat.ts` (https://sweettalk.pages.dev/api/chat)
- **iOS는 `ios-native/` (SwiftUI, iOS 17+)**. 스킴 `SweetTalk`, `com.addvalue.sweettalk`, 팀 A7QB8PT33N, XcodeGen(`project.yml`)
- 웹(`src/`)·Android·`ios/`(옛 Capacitor)는 그대로 남아 있음

## 현재 상태
- 2026-12-11 main 배포 완료: 운영 서버는 Workers AI(`@cf/zai-org/glm-4.7-flash`, Pages 바인딩 `AI`).
- 운영 API에서 4개 언어 답변·번역·위험 요청 차단 확인. 한국어 말투가 어색한 답이 있었음(단순 시험 프롬프트 기준).
- 앱(언어 선택·아이콘 색 디자인)은 아이폰에 설치·실행됨. 화면 동작은 기기 확인 필요.

## 다음 할 일
- [ ] 기기에서 대화 품질·화면·언어 전환·백업·알림 확인 (`ios-native/SweetTalk/Views/`)
- [ ] 안 쓰는 `DEEPSEEK_API_KEY` Pages 비밀 값 삭제·키 폐기 (사용자 결정)
- [ ] 앱 아이콘의 흰 여백 제거 검토 (`ios-native/SweetTalk/Resources/Assets.xcassets`)

## 주의사항 / 결정된 사항
- 언어는 앱 설정에서 선택(ko/en/ja/zh-CN, `AppleLanguages` 저장). 글꼴·글자 크기 설정은 Dynamic Type으로 대체.
- main에 푸시하면 Cloudflare Pages가 운영 배포함.
- 백업 JSON은 웹 버전과 호환. 옛 Capacitor 앱의 localStorage 자동 이전은 없음.
- 문자열 키는 한국어 원문(`Resources/Localizable.xcstrings`). 새 문자열은 4개 언어를 함께 추가.
- 파일 추가 후 `cd ios-native && xcodegen generate`.
- 약관·처리방침은 `docs/*_<lang>.md`를 `SweetTalk/Legal/*.txt`로 복사해 번들함(수정 시 함께 갱신).

## 최근 세션 로그
- 2026-12-11 — AI 바인딩 추가, main 병합·배포, 운영 API 시험 / 기기 확인 필요
- 2026-12-11 — 언어 선택·디자인·Workers AI 교체(브랜치), 아이폰 설치 / AI 바인딩과 병합 필요
- 2026-12-11 — SwiftUI 네이티브 앱 작성(HIG 적용), 아이폰 설치 / 기기 화면 확인 필요
