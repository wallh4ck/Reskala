import SwiftUI

@main
struct ReskalaApp: App {
    @StateObject private var store = TechCardStore()

    var body: some Scene {
        WindowGroup {
            TechCardListView()
                .environmentObject(store)
                .tint(.reskalaAccent)
        }
    }
}
