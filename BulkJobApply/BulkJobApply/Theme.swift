import SwiftUI

// MARK: - Brand Palette

enum Brand {
    /// Primary violet  #6C3AE8
    static let violet  = Color(red: 0.424, green: 0.227, blue: 0.910)
    /// Deep indigo     #3D49EE
    static let indigo  = Color(red: 0.239, green: 0.286, blue: 0.933)
    /// Emerald green   #0DCC99
    static let emerald = Color(red: 0.051, green: 0.800, blue: 0.600)

    // MARK: - Per-status colour
    static func statusColor(for status: ApplicationStatus) -> Color {
        switch status {
        case .draft:     return Color(.systemGray)
        case .sent:      return indigo
        case .interview: return Color.orange
        case .offer:     return emerald
        case .rejected:  return Color(red: 0.86, green: 0.22, blue: 0.22)
        case .withdrawn: return Color(.systemGray2)
        }
    }

    // MARK: - Per-company avatar colour (solid, varies by name)
    private static let avatarColors: [Color] = [
        violet,
        Color(red: 0.14, green: 0.56, blue: 0.86),  // blue
        Color(red: 0.93, green: 0.42, blue: 0.14),  // orange
        emerald,
        Color(red: 0.80, green: 0.25, blue: 0.55),  // rose
    ]

    static func avatarColor(for name: String) -> Color {
        // String.hashValue is reseeded every launch, so it can't give a stable colour.
        let sum = name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return avatarColors[sum % avatarColors.count]
    }
}

// MARK: - Primary Button

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                Brand.violet
                    .opacity(configuration.isPressed ? 0.78 : 1.0)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Selection Circle

struct SelectionCircle: View {
    let isSelected: Bool
    var size: CGFloat = 28

    var body: some View {
        ZStack {
            Circle().fill(isSelected ? Brand.violet : Color(.systemGray5))
            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .animation(.easeOut(duration: 0.12), value: isSelected)
    }
}

// MARK: - Company Avatar

struct CompanyAvatar: View {
    let name: String
    var size: CGFloat = 44

    var initial: String { String(name.prefix(1)).uppercased() }

    var body: some View {
        ZStack {
            Brand.avatarColor(for: name)
            Text(initial)
                .font(.system(size: size * 0.40, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.28))
    }
}

// MARK: - Status Badge

struct StatusBadge: View {
    let status: ApplicationStatus

    var body: some View {
        let color = Brand.statusColor(for: status)
        Text(status.rawValue)
            .font(.caption2.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.12))
            .foregroundStyle(color)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Accent Icon (empty-state hero)

struct AccentIcon: View {
    let systemName: String
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28)
                .fill(Color(.systemGray6))
                .frame(width: size * 1.3, height: size * 1.3)
            Image(systemName: systemName)
                .font(.system(size: size * 0.55, weight: .semibold))
                .foregroundStyle(Brand.violet)
        }
    }
}

// MARK: - Safe Mark (logo)

struct SafeMark: View {
    var size: CGFloat = 112

    var body: some View {
        Canvas { context, canvasSize in
            let unit = canvasSize.width / 100
            context.scaleBy(x: unit, y: unit)

            let door = GraphicsContext.Shading.color(Brand.violet)
            let cutout = GraphicsContext.Shading.color(Color(.systemBackground))

            func fill(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, radius: CGFloat) {
                let rect = CGRect(x: x, y: y, width: w, height: h)
                context.fill(Path(roundedRect: rect, cornerRadius: radius), with: door)
            }

            fill(24, 82, 13, 10, radius: 3)
            fill(63, 82, 13, 10, radius: 3)
            fill(7, 27, 10, 14, radius: 3)
            fill(7, 57, 10, 14, radius: 3)
            fill(12, 11, 76, 76, radius: 14)

            let seam = CGRect(x: 21, y: 20, width: 58, height: 58)
            context.stroke(Path(roundedRect: seam, cornerRadius: 7), with: cutout, lineWidth: 3)

            let center = CGPoint(x: 50, y: 49)
            let ring = CGRect(x: 37, y: 36, width: 26, height: 26)
            context.stroke(Path(ellipseIn: ring), with: cutout, lineWidth: 5)

            var spokes = Path()
            for degrees in [-90.0, 30.0, 150.0] {
                let angle = degrees * Double.pi / 180
                spokes.move(to: center)
                spokes.addLine(to: CGPoint(x: center.x + 21 * CGFloat(cos(angle)),
                                           y: center.y + 21 * CGFloat(sin(angle))))
            }
            context.stroke(spokes, with: cutout, style: StrokeStyle(lineWidth: 6, lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
