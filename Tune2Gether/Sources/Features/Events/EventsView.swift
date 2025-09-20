import SwiftUI
import Core

public struct EventsView: View {
    public struct EventItem: Identifiable { public let id: String; public let name: String; public let city: String; public let dateRange: String; public let genres: [String]; public let instagramHandle: String? }
    @State private var events: [EventItem] = []
    @State private var media: [String: [URL]] = [:]
    @State private var isLoading = false
    public let loader: () async -> [EventItem]
    public let mediaLoader: (String) async -> [URL]
    public init(loader: @escaping () async -> [EventItem], mediaLoader: @escaping (String) async -> [URL] = { _ in [] }) { self.loader = loader; self.mediaLoader = mediaLoader }
    public var body: some View {
        Group {
            if isLoading {
                List(0..<8, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.secondary.opacity(0.15))
                        .frame(height:60)
                        .redacted(reason: .placeholder)
                }
            } else {
                List(events) { e in
            VStack(alignment: .leading, spacing: 8) {
                Text(e.name).font(.headline)
                Text(e.city + " • " + e.dateRange).font(.subheadline)
                if !e.genres.isEmpty { Text(e.genres.prefix(4).joined(separator: ", ")).font(.caption) }
                if let handle = e.instagramHandle, let urls = media[handle], !urls.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(urls, id: \.self) { url in
                                ZStack {
                                    Rectangle().fill(Color.secondary.opacity(0.1)).frame(width: 100, height: 100).cornerRadius(8)
                                    Text(handle.prefix(8)).font(.caption2)
                                }
                            }
                        }
                    }.frame(height: 110)
                }
            }
            .task {
                if let handle = e.instagramHandle, media[handle] == nil {
                    media[handle] = await mediaLoader(handle)
                }
            }
                }
            }
        }
        .task {
            isLoading = true
            events = await loader()
            isLoading = false
        }
        .navigationTitle("Events")
    }
}

#Preview { EventsView(loader: { [] }) }
