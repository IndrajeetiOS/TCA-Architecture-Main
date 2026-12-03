import SwiftUI
import ComposableArchitecture

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(
                store: Store(
                    initialState: ProductFeature.State()
                ) {
                    ProductFeature()
                }
            )
        }
    }
}
