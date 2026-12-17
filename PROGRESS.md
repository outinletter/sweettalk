# PROGRESS — SweetTalk

## 프로젝트 개요
- AI 연인 대화·언어 연습 앱. 서버: `functions/api/chat.ts` (https://sweettalk.pages.dev/api/chat)
- **iOS는 `ios-native/` (SwiftUI, iOS 17+)**. 스킴 `SweetTalk`, `com.addvalue.sweettalk`, 팀 A7QB8PT33N, XcodeGen(`project.yml`)
- 웹(`src/`)·Android·`ios/`(옛 Capacitor)는 그대로 남아 있음

## 현재 상태
- 2026-12-11 4개 탭 디자인에 화면 문제 수정(필터 칩 겹침, 기본 친구 중복, 말풍선 여백, 번역 언어 표시) 반영.
- 빌드·`swift test`(6개) 통과, 아이폰에 `5d34881`(대화창 아이콘 수정) 설치·실행함. 화면은 사용자 확인 필요. 입력창 연습 버튼은 메뉴(복습만 절반 높이 창), 설치함.
- 운영 서버는 Workers AI `workers-ai-v2`(재시도). 모델은 `glm-4.7-flash`.

## 다음 할 일
- [ ] ASC 구독 상품(그룹 22717743, 상품 6848548176 `com.addvalue.sweettalk.yearly`, 1년 0.99 USD 175개 지역, 4개 언어 현지화)은 생성됨. 남은 것: 심사용 스크린샷(구독 화면), 빌드 3 업로드·샌드박스 구매 확인(`ios-native/SweetTalk/App/Subscription.swift`). 약관·처리방침에 구독 내용 추가 검토(`docs/`, `SweetTalk/Legal/`)
- [ ] 모델 교체 여부: 한국어는 `gemma-4-26b-a4b-it`가 가장 나으나 느림(15~45초), 속도 재측정 필요 (`server/safety.ts`)
- [ ] 메시지당 서버 요청 3건(답변+번역 2) 줄이기 (`ios-native/SweetTalk/App/AppStore.swift`)
- [ ] 기기에서 홈·탭·필터·채팅·학습 시간·언어 전환 확인 (`ios-native/SweetTalk/Views/`)
- [ ] 대화 언어를 영어로 고정할지 결정 (시안은 영어 대화) (`ios-native/SweetTalk/App/AIService.swift`)
- [ ] 안 쓰는 `DEEPSEEK_API_KEY` 비밀 값 삭제·키 폐기 (사용자 결정)
- [ ] 앱 아이콘의 흰 여백 제거 검토

## 주의사항 / 결정된 사항
- 언어는 앱 설정에서 선택(ko/en/ja/zh-CN, `AppleLanguages` 저장). 글꼴·글자 크기 설정은 Dynamic Type으로 대체.
- main에 푸시하면 Cloudflare Pages가 운영 배포함.
- 백업 JSON은 웹 버전과 호환. 옛 Capacitor 앱의 localStorage 자동 이전은 없음.
- 문자열 키는 한국어 원문(`Resources/Localizable.xcstrings`). 새 문자열은 4개 언어를 함께 추가.
- 파일 추가 후 `cd ios-native && xcodegen generate`.
- 약관·처리방침은 `docs/*_<lang>.md`를 `SweetTalk/Legal/*.txt`로 복사해 번들함(수정 시 함께 갱신).

## 최근 세션 로그
- 2026-12-17 — ASC 구독 그룹·상품 생성(가격·현지화), 운영 API 3회 시험 모두 200 / 채팅 간헐 HTTP 500 원인(서버 로그) 미확인
- 2026-12-17 — 무료 하루 10회 제한·StoreKit 연 구독 코드·페이월 추가, 빌드 3, 빌드·테스트 통과 / ASC 상품 생성·기기 확인 필요
- 2026-12-17 — ASC 앱 레코드 생성(SweetTalk, SKU sweettalk-ios-1), 1.0(2) TestFlight 업로드 성공 / 무료 하루 10회 제한·연 구독 0.99(StoreKit, ASC 상품 생성) 구현 필요
- 2026-12-11 — 채팅 키보드 닫기 버튼 추가, 설치함 / 화면 확인 필요
- 2026-12-11 — 연습 버튼을 팝업 메뉴로 변경, 설치함 / 화면 확인 필요
- 2026-12-11 — 연습 버튼 아이콘을 `text.bubble`로 교체, 설치함 / 화면 확인 필요
- 2026-12-11 — 대화창 상단은 더 보기 하나, 연습 버튼은 입력창 옆으로, 설치함 / 화면 확인 필요
- 2026-12-11 — 화면 문제 수정·설치, 모델 6종 비교 / 화면 확인, 모델 결정 필요
- 2026-12-11 — 500 수정 배포(`workers-ai-v2`), 운영 시험 10/10 성공 / 기기 확인 필요
- 2026-12-11 — 앱의 HTTP 500 재현(AI 지연), 서버 재시도 추가·테스트 13개 통과 / 배포 승인 대기
- 2026-12-11 — 디자인 시안 반영·설치 / 기기 화면 확인 필요
- 2026-12-11 — AI 바인딩 추가, main 병합·배포, 운영 API 시험 / 기기 확인 필요
- 2026-12-11 — 언어 선택·디자인·Workers AI 교체(브랜치), 아이폰 설치 / AI 바인딩과 병합 필요
