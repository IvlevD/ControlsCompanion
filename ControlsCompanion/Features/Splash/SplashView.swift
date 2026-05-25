import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Image("SplashImage")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}
