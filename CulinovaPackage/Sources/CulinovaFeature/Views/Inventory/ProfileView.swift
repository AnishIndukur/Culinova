#if os(iOS)
import SwiftUI

public struct ProfileView: View {
    public init() {}

    public var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Profile",
                systemImage: "person.circle",
                description: Text("Coming soon — badges, stats, and preferences.")
            )
            .navigationTitle("Profile")
        }
    }
}
#endif
