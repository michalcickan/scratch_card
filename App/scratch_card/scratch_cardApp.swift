import SwiftUI
import Navigation
import SwiftData

@main
struct scratch_cardApp: App {
    var body: some Scene {
        WindowGroup {
            AppNavigationView(initialRoute: HomeConfigurator())
        }
        .modelContainer(AppModelContainer.shared)
    }
}
