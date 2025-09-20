import SwiftUI

public struct SkeletonLine: View { let width: CGFloat?; let height: CGFloat
    @State private var phase: CGFloat = -1
    public init(width: CGFloat? = nil, height: CGFloat = 14) { self.width = width; self.height = height }
    public var body: some View {
        Rectangle()
            .fill(LinearGradient(colors: [.gray.opacity(0.25), .gray.opacity(0.45), .gray.opacity(0.25)], startPoint: .leading, endPoint: .trailing))
            .frame(width: width, height: height)
            .mask(Rectangle().fill(Color.white).modifier(Shimmer(phase: phase)))
            .onAppear { withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) { phase = 1 } }
            .cornerRadius(height/2)
            .redacted(reason: .placeholder)
    }
    private struct Shimmer: AnimatableModifier { var phase: CGFloat; var animatableData: CGFloat { get { phase } set { phase = newValue } }
        func body(content: Content) -> some View { content.overlay(LinearGradient(colors: [.white.opacity(0), .white.opacity(0.6), .white.opacity(0)], startPoint: .leading, endPoint: .trailing).offset(x: phase * 150)) }
    }
}
public struct ListSkeleton: View {
    let rows: Int
    public init(rows: Int = 6) { self.rows = rows }
    public var body: some View {
        VStack(spacing: 12) {
            ForEach(0..<rows, id: \.self) { _ in
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 8).fill(Color.gray.opacity(0.3)).frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 4).fill(Color.gray.opacity(0.3)).frame(height: 14)
                        RoundedRectangle(cornerRadius: 4).fill(Color.gray.opacity(0.3)).frame(width: 140, height: 10)
                    }
                }
            }
        }
        .padding(.horizontal)
        .redacted(reason: .placeholder)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading content")
    }
}

public struct ProfileSkeleton: View {
    public init() {}
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SkeletonLine(width: 180, height: 28)
            SkeletonLine(width: 260)
            SkeletonLine(width: 220)
            SkeletonLine(width: 200)
    }
    .padding()
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("Loading profile")
    }
}

#Preview { ProfileSkeleton() }
