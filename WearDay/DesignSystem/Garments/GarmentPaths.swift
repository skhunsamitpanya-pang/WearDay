import SwiftUI

/// Vector flat-lay illustrations for every garment kind, drawn in a
/// 100 × 100 box. `outline` is filled with the garment color, `details`
/// (seams, buttons, laces) are stroked on top.
nonisolated enum GarmentPaths {
    static func outline(for kind: GarmentKind) -> Path {
        var p = PathBuilder()
        switch kind {
        case .tshirt:
            p.m(37, 14); p.q(63, 14, 50, 24); p.l(80, 17); p.l(97, 36); p.l(85, 47); p.l(76, 40)
            p.l(76, 90); p.q(24, 90, 50, 92); p.l(24, 40); p.l(15, 47); p.l(3, 36); p.l(20, 17); p.z()
        case .sweater:
            p.m(37, 13); p.q(63, 13, 50, 23); p.l(80, 17); p.q(96, 82, 93, 34); p.l(85, 85); p.l(77, 48)
            p.l(77, 91); p.l(23, 91); p.l(23, 48); p.l(15, 85); p.l(4, 82); p.q(20, 17, 7, 34); p.z()
        case .shirt, .blouse:
            p.m(39, 12); p.l(50, 24); p.l(61, 12); p.l(80, 16); p.q(96, 82, 92, 32); p.l(86, 84); p.l(77, 46)
            p.l(77, 90); p.q(23, 90, 50, 95); p.l(23, 46); p.l(14, 84); p.l(4, 82); p.q(20, 16, 8, 32); p.z()
        case .top:
            p.m(33, 8); p.l(37, 8); p.l(42, 30); p.q(58, 30, 50, 36); p.l(63, 8); p.l(67, 8); p.l(69, 30)
            p.q(76, 44, 74, 34); p.l(79, 92); p.q(21, 92, 50, 96); p.l(24, 44); p.q(31, 30, 26, 34); p.z()
        case .jeans, .trousers:
            p.m(25, 6); p.l(75, 6); p.l(78, 16); p.l(86, 94); p.l(60, 94); p.l(51, 36); p.l(49, 36)
            p.l(40, 94); p.l(14, 94); p.l(22, 16); p.z()
        case .shorts:
            p.m(23, 18); p.l(77, 18); p.l(79, 27); p.l(89, 72); p.l(59, 78); p.l(50, 46); p.l(41, 78)
            p.l(11, 72); p.l(21, 27); p.z()
        case .skirt:
            p.m(33, 12); p.l(67, 12); p.l(69, 22); p.l(88, 84); p.q(12, 84, 50, 94); p.l(31, 22); p.z()
        case .dress:
            p.m(37, 4); p.l(41, 4); p.l(44, 21); p.q(56, 21, 50, 27); p.l(59, 4); p.l(63, 4); p.l(67, 24)
            p.q(64, 42, 68, 34); p.l(88, 92); p.q(12, 92, 50, 99); p.l(36, 42); p.q(33, 24, 32, 34); p.z()
        case .jacket, .blazer:
            p.m(37, 10); p.l(50, 42); p.l(63, 10); p.l(81, 15); p.q(96, 84, 93, 32); p.l(86, 86); p.l(78, 48)
            p.l(78, 92); p.l(22, 92); p.l(22, 48); p.l(14, 86); p.l(4, 84); p.q(19, 15, 7, 32); p.z()
        case .coat:
            p.m(37, 6); p.l(50, 36); p.l(63, 6); p.l(81, 11); p.q(96, 80, 93, 28); p.l(86, 82); p.l(79, 44)
            p.l(84, 97); p.l(16, 97); p.l(21, 44); p.l(14, 82); p.l(4, 80); p.q(19, 11, 7, 28); p.z()
        case .tights:
            p.m(28, 5); p.l(72, 5); p.l(73, 18); p.l(66, 86); p.q(54, 92, 66, 96); p.l(51, 32); p.l(49, 32)
            p.l(46, 92); p.q(34, 86, 34, 96); p.l(27, 18); p.z()
        case .sneakers:
            p.m(8, 74); p.l(10, 52); p.q(22, 46, 14, 46); p.l(30, 50); p.q(46, 52, 38, 55); p.l(62, 56)
            p.q(84, 61, 76, 57); p.q(94, 70, 92, 63); p.l(94, 78); p.l(8, 78); p.z()
        case .boots:
            p.m(24, 8); p.l(50, 8); p.l(52, 52); p.q(72, 58, 60, 54); p.q(92, 68, 90, 60); p.l(92, 84)
            p.l(20, 84); p.q(24, 8, 18, 46); p.z()
        case .heels:
            p.m(12, 42); p.q(30, 56, 18, 54); p.l(60, 56); p.q(92, 68, 84, 58); p.q(88, 74, 96, 73)
            p.l(58, 74); p.q(30, 62, 42, 64); p.l(27, 94); p.l(23, 94); p.l(19, 62); p.q(12, 42, 13, 54); p.z()
        case .flats:
            p.m(8, 62); p.q(24, 54, 12, 54); p.q(46, 58, 34, 60); p.l(70, 57); p.q(94, 66, 88, 58)
            p.q(90, 74, 97, 72); p.l(12, 74); p.q(8, 62, 6, 69); p.z()
        case .sandals:
            p.rect(6, 68, 88, 9, radius: 4.5)
            p.strokeCurve(from: (26, 69), to: (52, 69), control: (39, 44), width: 5)
            p.strokeCurve(from: (58, 69), to: (84, 69), control: (71, 48), width: 5)
            p.strokeCurve(from: (10, 69), to: (24, 62), control: (12, 54), width: 4)
        case .bag:
            p.m(18, 40); p.l(82, 40); p.l(90, 90); p.q(10, 90, 50, 93); p.z()
            p.strokeCurve(from: (32, 41), to: (68, 41), control: (50, 4), width: 5)
        case .necklace:
            p.strokeCurve(from: (18, 8), to: (82, 8), control: (50, 102), width: 2.6)
            p.ellipse(43, 54, 14, 19)
        case .earrings:
            for x in [30.0, 70.0] {
                p.strokeCurve(from: (x, 12), to: (x, 26), control: (x + 9, 16), width: 2.4)
                p.ellipse(x - 3, 24, 6, 6)
                p.ellipse(x - 9, 32, 18, 26)
            }
        case .bracelet:
            p.strokeEllipse(14, 32, 72, 38, width: 9)
            p.ellipse(44, 26, 12, 12)
        case .ring:
            p.strokeEllipse(28, 42, 44, 44, width: 7)
            p.m(50, 16); p.l(61, 29); p.l(50, 42); p.l(39, 29); p.z()
        case .watch:
            p.rect(39, 2, 22, 96, radius: 7)
            p.ellipse(26, 26, 48, 48)
        case .belt:
            p.rect(4, 42, 92, 16, radius: 5)
            p.strokeRect(18, 36, 18, 28, radius: 3, width: 4.5)
        case .scarf:
            p.strokeEllipse(22, 8, 56, 26, width: 10)
            p.m(34, 28); p.l(31, 88); p.l(46, 90); p.l(49, 30); p.z()
            p.m(52, 30); p.l(57, 85); p.l(71, 82); p.l(65, 28); p.z()
        case .hat:
            p.ellipse(4, 56, 92, 24)
            p.m(28, 64); p.l(30, 34); p.q(70, 34, 50, 20); p.l(72, 64); p.z()
        case .sunglasses:
            p.rect(7, 38, 37, 27, radius: 11)
            p.rect(56, 38, 37, 27, radius: 11)
            p.strokeCurve(from: (43, 45), to: (57, 45), control: (50, 38), width: 3)
            p.strokeCurve(from: (8, 43), to: (2, 38), control: (4, 41), width: 3)
            p.strokeCurve(from: (92, 43), to: (98, 38), control: (96, 41), width: 3)
        case .hairAccessory:
            p.m(50, 48); p.l(12, 26); p.q(12, 74, 2, 50); p.l(50, 52); p.z()
            p.m(50, 48); p.l(88, 26); p.q(88, 74, 98, 50); p.l(50, 52); p.z()
            p.m(46, 56); p.l(36, 86); p.l(43, 84); p.l(49, 60); p.z()
            p.m(54, 56); p.l(64, 86); p.l(57, 84); p.l(51, 60); p.z()
            p.ellipse(41, 39, 18, 22)
        case .other:
            p.rect(22, 22, 56, 56, radius: 16)
        }
        return p.path
    }

    static func details(for kind: GarmentKind) -> Path {
        var p = PathBuilder()
        switch kind {
        case .tshirt:
            p.m(41, 15); p.q(59, 15, 50, 21)
            p.m(82, 43); p.l(93, 33); p.m(18, 43); p.l(7, 33)
        case .sweater:
            p.m(40, 15); p.q(60, 15, 50, 20)
            p.m(23, 85); p.l(77, 85)
            p.m(5, 76); p.l(16, 79); p.m(95, 76); p.l(84, 79)
        case .shirt, .blouse:
            p.m(39, 12); p.l(43, 22); p.l(50, 24); p.m(61, 12); p.l(57, 22); p.l(50, 24)
            p.m(50, 24); p.l(50, 91)
            for y in [34.0, 48, 62, 76] { p.ellipse(48.8, y, 2.4, 2.4) }
            p.m(6, 76); p.l(15, 78); p.m(94, 76); p.l(85, 78)
        case .top:
            p.m(23, 86); p.q(77, 86, 50, 90)
        case .jeans, .trousers:
            p.m(23, 14); p.l(77, 14)
            p.m(50, 14); p.q(47, 30, 50, 24)
            p.m(28, 14); p.q(37, 23, 30, 22); p.m(72, 14); p.q(63, 23, 70, 22)
            if kind == .jeans { p.m(18, 86); p.l(39, 86); p.m(61, 86); p.l(83, 86) }
        case .shorts:
            p.m(22, 26); p.l(78, 26)
            p.m(13, 66); p.l(41, 72); p.m(87, 66); p.l(59, 72)
        case .skirt:
            p.m(32, 22); p.l(68, 22)
            p.m(41, 22); p.l(33, 87); p.m(50, 22); p.l(50, 90); p.m(59, 22); p.l(67, 87)
        case .dress:
            p.m(36, 42); p.q(64, 42, 50, 45)
            p.m(45, 46); p.l(38, 92); p.m(55, 46); p.l(62, 92)
        case .jacket, .blazer:
            p.m(37, 10); p.l(42, 28); p.l(50, 42); p.m(63, 10); p.l(58, 28); p.l(50, 42)
            p.m(50, 42); p.l(50, 92)
            p.m(28, 72); p.l(40, 72); p.m(60, 72); p.l(72, 72)
            p.ellipse(47.5, 55, 3, 3); p.ellipse(47.5, 67, 3, 3)
        case .coat:
            p.m(37, 6); p.l(42, 24); p.l(50, 36); p.m(63, 6); p.l(58, 24); p.l(50, 36)
            p.m(50, 36); p.l(50, 97)
            p.m(20, 58); p.l(80, 58)
            p.m(45, 55); p.l(55, 61); p.m(55, 55); p.l(45, 61)
        case .tights:
            p.m(27, 12); p.l(73, 12)
        case .sneakers:
            p.m(8, 70); p.l(94, 70)
            p.m(38, 55); p.l(44, 62); p.m(45, 55); p.l(51, 62); p.m(52, 56); p.l(58, 63)
            p.m(14, 52); p.l(16, 68)
        case .boots:
            p.m(20, 77); p.l(92, 77)
            p.m(47, 14); p.l(48, 50)
        case .heels:
            p.m(56, 70); p.q(88, 71, 76, 68)
        case .flats:
            p.m(10, 70); p.l(94, 70)
            p.ellipse(60, 56, 7, 5)
        case .sandals:
            p.m(8, 73); p.l(92, 73)
        case .bag:
            p.m(18, 40); p.l(22, 58); p.q(78, 58, 50, 63); p.l(82, 40)
            p.ellipse(47, 57, 6, 6)
        case .necklace:
            p.ellipse(47, 59, 5, 7)
        case .earrings:
            p.ellipse(26, 38, 8, 12); p.ellipse(66, 38, 8, 12)
        case .bracelet:
            p.ellipse(19, 37, 62, 28)
        case .ring:
            p.m(39, 29); p.l(61, 29); p.m(50, 16); p.l(50, 42)
        case .watch:
            p.ellipse(31, 31, 38, 38)
            p.m(50, 50); p.l(50, 38); p.m(50, 50); p.l(59, 55)
        case .belt:
            p.m(27, 50); p.l(38, 50)
            for x in [60.0, 68, 76] { p.ellipse(x, 48.5, 3, 3) }
        case .scarf:
            for x in [32.0, 37, 42, 47] { p.m(x, 88); p.l(x - 0.5, 94) }
            for x in [58.0, 63, 68] { p.m(x, 84); p.l(x + 0.5, 90) }
        case .hat:
            p.m(29, 55); p.l(71, 55); p.m(29, 60); p.l(71, 60)
        case .sunglasses:
            p.m(12, 44); p.q(24, 41, 18, 41); p.m(61, 44); p.q(73, 41, 67, 41)
        case .hairAccessory:
            p.m(16, 34); p.q(16, 66, 10, 50); p.m(84, 34); p.q(84, 66, 90, 50)
        case .other:
            p.m(36, 50); p.l(64, 50)
        }
        return p.path
    }
}

/// Tiny path DSL so the shapes above stay readable.
nonisolated struct PathBuilder {
    private(set) var path = Path()

    mutating func m(_ x: Double, _ y: Double) { path.move(to: CGPoint(x: x, y: y)) }
    mutating func l(_ x: Double, _ y: Double) { path.addLine(to: CGPoint(x: x, y: y)) }
    /// Quad curve to (x, y) with control point (cx, cy).
    mutating func q(_ x: Double, _ y: Double, _ cx: Double, _ cy: Double) {
        path.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: cx, y: cy))
    }
    mutating func z() { path.closeSubpath() }

    mutating func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, radius: Double) {
        path.addRoundedRect(in: CGRect(x: x, y: y, width: w, height: h), cornerSize: CGSize(width: radius, height: radius))
    }

    mutating func ellipse(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        path.addEllipse(in: CGRect(x: x, y: y, width: w, height: h))
    }

    /// A curve converted to a fillable band (straps, chains, handles).
    mutating func strokeCurve(from a: (Double, Double), to b: (Double, Double), control c: (Double, Double), width: Double) {
        var curve = Path()
        curve.move(to: CGPoint(x: a.0, y: a.1))
        curve.addQuadCurve(to: CGPoint(x: b.0, y: b.1), control: CGPoint(x: c.0, y: c.1))
        path.addPath(curve.strokedPath(StrokeStyle(lineWidth: width, lineCap: .round)))
    }

    mutating func strokeEllipse(_ x: Double, _ y: Double, _ w: Double, _ h: Double, width: Double) {
        path.addPath(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)).strokedPath(StrokeStyle(lineWidth: width)))
    }

    mutating func strokeRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, radius: Double, width: Double) {
        let rect = Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: radius)
        path.addPath(rect.strokedPath(StrokeStyle(lineWidth: width)))
    }
}

/// Scales a 100 × 100 garment path into any rect, keeping its aspect ratio.
nonisolated struct GarmentShape: Shape {
    let kind: GarmentKind
    var details = false

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 100
        let transform = CGAffineTransform(translationX: rect.midX - 50 * scale, y: rect.midY - 50 * scale)
            .scaledBy(x: scale, y: scale)
        let source = details ? GarmentPaths.details(for: kind) : GarmentPaths.outline(for: kind)
        return source.applying(transform)
    }
}
