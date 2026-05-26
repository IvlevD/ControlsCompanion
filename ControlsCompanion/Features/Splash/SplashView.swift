import SwiftUI

struct SplashView: View {
    var body: some View {
        GeometryReader { geo in
            Image("SplashImage")
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
}
