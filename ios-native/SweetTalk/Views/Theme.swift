import SwiftUI

/// 앱 아이콘의 색: 민트 배경, 틸·흰색 말풍선, 핑크 글자, 노란 후드.
struct SkyBackground: View {
    var body: some View {
        LinearGradient(colors: [Color("SkyTop"), Color("SkyBottom")], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

extension View {
    /// 목록·폼의 기본 회색 배경 대신 아이콘 색 배경을 쓴다.
    func skyBackground() -> some View {
        scrollContentBackground(.hidden).background { SkyBackground() }
    }
}
