import SwiftUI

@main
struct KnotCuePocketApp: App {
    @StateObject private var store = KnotCueStore()
    @StateObject private var premiumStore = PremiumStore()

    var body: some Scene {
        WindowGroup {
            AppView()
                .environmentObject(store)
                .environmentObject(premiumStore)
        }
    }
}
