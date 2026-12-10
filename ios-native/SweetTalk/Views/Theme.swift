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

extension View {
    /// 흰 카드: 둥근 모서리와 옅은 그림자.
    func card(_ fill: Color = Color("Surface"), radius: CGFloat = 20) -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: .rect(cornerRadius: radius, style: .continuous))
            .shadow(color: .black.opacity(0.07), radius: 8, y: 3)
    }

    /// 목록 안에서 카드를 놓는 행 설정.
    func cardRow() -> some View {
        listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
    }
}
