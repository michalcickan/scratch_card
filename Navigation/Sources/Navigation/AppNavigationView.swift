import Foundation
import SwiftUI

public struct AppNavigationView: View {
    @StateObject private var appRouter: AppRouter
    let initialRoute: any Configurable
    
    public init(appRouter: AppRouter = AppRouter(), initialRoute: any Configurable) {
        self._appRouter = StateObject(wrappedValue: appRouter)
        self.initialRoute = initialRoute
    }
    
    public var body: some View {
        NavigationStack(path: $appRouter.paths) {
            initialRoute
                .makeView(coordinator: appRouter)
                .navigationDestination(for: AnyConfigurable.self) { route in
                    route.makeView(coordinator: appRouter)
                }
        }
        .sheet(item: $appRouter.presentedModal) { route in
            NavigationStack { route.makeView(coordinator: appRouter) }
        }
        .alert(for: $appRouter.presentedAlert)
    }
}
