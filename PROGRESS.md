# PROGRESS — SweetTalk

## 프로젝트 개요
- AI 연인 대화·언어 연습 앱. 서버: `functions/api/chat.ts` (https://sweettalk.pages.dev/api/chat)
- **iOS는 `ios-native/` (SwiftUI, iOS 17+)**. 스킴 `SweetTalk`, `com.addvalue.sweettalk`, 팀 A7QB8PT33N, XcodeGen(`project.yml`)
- 웹(`src/`)·Android·`ios/`(옛 Capacitor)는 그대로 남아 있음

## 현재 상태
- 2026-12-17 22:3x 앱 심사 제출함: 앱 1.0(3) + 구독 그룹·구독 `com.addvalue.sweettalk.yearly` 3개 항목. 결과 대기(최대 48시간), 결과 이메일 확인.
- 빌드 3 = 무료 하루 10회 제한, StoreKit 연 구독·페이월, 메시지 삭제, 입력 중 점, 오류 코드, 남은 오류 말풍선 정리. 아이폰에 설치됨, 기기 확인 일부(심사 영상에 촬영됨).
- 서버: 답변+입력 검사 병렬, 출력 검사 순차, hedge, 번역은 단일 호출. 안전 검사 기본 켜짐. 운영 시험 20/20 성공(1.7~7초).

## 다음 할 일
- [ ] 심사 결과 확인(거절 시 사유 답변·재제출). 샌드박스 구매는 심사 중 확인되지 않았으니 기기에서 구독 구매·복원 확인
- [ ] 기기 확인: 구독 화면·무료 10회 제한·메시지 삭제·입력 중 표시·오류 코드(서버 재시험 후 SAFETY_UNREADABLE 사라졌는지)
- [ ] 모델 교체 여부: 한국어는 `gemma-4-26b-a4b-it`가 가장 나으나 느림(15~45초), 속도 재측정 필요 (`server/safety.ts`)
- [ ] 답변 생성 지연(가끔 15초+) 줄이기: 모델 비교·출력 검사 모델 교체 검토, 번역을 답변과 한 요청으로 합치기 (`functions/api/chat.ts`, `ios-native/SweetTalk/App/AppStore.swift`)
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
- **안전 검사 모델은 입력에 페르소나가 있으면 판정 대신 페르소나를 연기한다** → 검사 텍스트는 `<document>` 태그로 감싸고 형식을 앞뒤로 지시(`server/safety.ts`). 프롬프트 수정 시 안전/차단 사례를 `wrangler dev --remote`로 시험할 것.
- 로컬 `main`은 원격과 갈라져 있음(작업 폴더에 무관한 수정 다수). 푸시는 `git worktree add <경로> origin/main --detach`에서 해당 파일만 복사해 커밋. 복사 전 `git diff`로 내 변경만 있는지 확인(되감기 후 남은 수정이 섞이면 안전 검사가 꺼진 채 배포된 적 있음).
- ASC 심사 메타데이터(제출됨): 부제 'AI 친구와 영어 회화·번역 연습', 교육, 연령 등급 18+(데이팅 예, 선정적 테마 드문), 가격 무료, 프라이버시 처리방침 URL `https://outinletter.github.io/privacy-policy/sweettalk.html`(지원 URL 동일), 수집 데이터 선언(기타 사용자 콘텐츠·대략적 위치·기타 데이터, 앱 기능, 연결 안 됨·추적 안 함). 스크린샷은 `store/ad/asc/`(iPhone 1206×2622, iPad 2064×2752 — iPad용은 iPhone 광고를 캔버스에 얹은 것). 심사 영상 `LiteRec-20261217-214519.mov`.
- ASC: 구독 그룹 22717743, 상품 6848548176, 앱 ID 6848542374. 첫 구독은 새 앱 버전과 함께 심사 제출.
- 약관·처리방침은 `docs/*_<lang>.md`를 `SweetTalk/Legal/*.txt`로 복사해 번들함(수정 시 함께 갱신).

## 최근 세션 로그
- 2026-12-17 — 약관·처리방침에 구독 내용 추가(4개 언어)·웹 처리방침 `sweettalk.html` 게시, 광고 스크린샷·ASC 메타데이터·연령 등급·프라이버시 입력, 빌드 3 업로드, 앱+구독 심사 제출 / 심사 결과 대기
- 2026-12-17 — 안전 검사가 페르소나를 연기해 SAFETY_UNREADABLE 나던 원인 수정·hedge·번역 단일 호출·입력 중 표시 배포, 실수로 꺼졌던 안전 검사 복구(`f568f9a`) / 기기 확인 필요
- 2026-12-17 — ASC 구독 그룹·상품 생성(가격·현지화), 운영 API 3회 시험 모두 200 / 채팅 간헐 HTTP 500 원인(서버 로그) 미확인
- 2026-12-17 — 무료 하루 10회 제한·StoreKit 연 구독 코드·페이월 추가, 빌드 3, 빌드·테스트 통과 / ASC 상품 생성·기기 확인 필요
- 2026-12-17 — ASC 앱 레코드 생성(SweetTalk, SKU sweettalk-ios-1), 1.0(2) TestFlight 업로드 성공 / 무료 하루 10회 제한·연 구독 0.99(StoreKit, ASC 상품 생성) 구현 필요
- 2026-12-11 — 채팅 키보드 닫기 버튼 추가, 설치함 / 화면 확인 필요
- 2026-12-11 — 연습 버튼을 팝업 메뉴로 변경, 설치함 / 화면 확인 필요
- 2026-12-11 — 연습 버튼 아이콘을 `text.bubble`로 교체, 설치함 / 화면 확인 필요
- 2026-12-11 — 대화창 상단은 더 보기 하나, 연습 버튼은 입력창 옆으로, 설치함 / 화면 확인 필요
- 2026-12-11 — 화면 문제 수정·설치, 모델 6종 비교 / 화면 확인, 모델 결정 필요
