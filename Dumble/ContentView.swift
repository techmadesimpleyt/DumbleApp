import SwiftUI

struct ContentView: View {
    @StateObject private var store = AppStore()

    var body: some View {
        ZStack {
            if store.currentGame == nil {
                SetupView()
                    .environmentObject(store)
            } else if store.currentGame?.isFinished == true {
                WinnerView()
                    .environmentObject(store)
            } else {
                GameView()
                    .environmentObject(store)
            }

            // Bust animation overlay — lives at root so it covers everything
            if store.showBustAnimation, let player = store.currentBustPlayer {
                BustOverlayView(player: player) {
                    store.nextBustAnimation()
                }
                .zIndex(100)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: store.showBustAnimation)
    }
}
