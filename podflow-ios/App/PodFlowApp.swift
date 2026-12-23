import SwiftUI
import Authentication

@main
struct PodFlowApp: App {
    // RootRouter and its 3-tab model are fully built but still not attached
    // to the visible hierarchy — Discover and Library don't exist as real
    // screens yet, and wiring a tab bar to two empty destinations would be
    // placeholder UI by another name. `RootContentView` (a NavigationStack
    // around Home, Episode Detail, Show, Creator, and Search) is the actual
    // root for now; the tab bar attaches once its siblings exist.
    @State private var rootRouter = RootRouter()

    // Guest by default, fully functional without signing in — nothing in
    // any screen should ever check this to decide whether to render
    // content. Available via the environment for the pieces that do need
    // it (a future Profile/Settings, or a contextual save prompt).
    @State private var authSession = AuthSession()

    var body: some Scene {
        WindowGroup {
            RootContentView()
                .environment(authSession)
        }
    }
}
