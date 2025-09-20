import SwiftUI
import Core

public struct RecommendationsView: View {
    public struct Recommendation: Identifiable { public let id: String; public let title: String; public let subtitle: String }
    @State private var recs: [Recommendation] = []
    public let loader: () async -> [Recommendation]
    public init(loader: @escaping () async -> [Recommendation]) { self.loader = loader }
    public var body: some View {
        List(recs) { r in VStack(alignment: .leading) { Text(r.title).font(.headline); Text(r.subtitle).font(.caption) } }
            .task { recs = await loader() }
            .navigationTitle("For You")
    }
}

#Preview { RecommendationsView { [] } }
