// swift-tools-version:5.9
// 시뮬레이터 없이 macOS에서 핵심 로직만 테스트한다: swift test
import PackageDescription
let package = Package(
    name: "SweetTalkCore",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "SweetTalkCore", path: "SweetTalk/Core"),
        .testTarget(name: "SweetTalkCoreTests", dependencies: ["SweetTalkCore"], path: "Tests"),
    ]
)
