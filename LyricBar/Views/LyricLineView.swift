import SwiftUI

struct LyricLineView: View {
    let text: String
    let distance: Int // 0 = current, 1 = adjacent, 2+ = far
    let baseSize: CGFloat

    var body: some View {
        Text(text.isEmpty ? "..." : text)
            .font(.system(size: fontSize))
            .fontWeight(distance == 0 ? .semibold : .regular)
            .foregroundStyle(.white.opacity(opacity))
            .multilineTextAlignment(.center)
            .lineLimit(2)
    }

    private var fontSize: CGFloat {
        switch distance {
        case 0: return baseSize
        case 1: return baseSize - 3
        default: return baseSize - 6
        }
    }

    private var opacity: Double {
        switch distance {
        case 0: return 1.0
        case 1: return 0.6
        default: return 0.3
        }
    }
}
