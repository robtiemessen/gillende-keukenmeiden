import SwiftUI

enum Verf {
    static func hex(_ v: UInt32) -> Color { Color(red: Double(v >> 16 & 255) / 255, green: Double(v >> 8 & 255) / 255, blue: Double(v & 255) / 255) }
    static let inkt = hex(0x14202B), rood = hex(0xD9301F), geel = hex(0xFFC928), wit = hex(0xFFF8E8), huid = hex(0xFFC9A0)
    static let blauw = hex(0x2A6FB0), papier = hex(0xC92A1C), raam = hex(0x23404E), licht = hex(0xFFD978)
    /// 0 = goud, 1 = groen, 2 = rood, 3 = geel, 4 = blauw
    static let vonk = [hex(0xFFE08A), hex(0x7CF08A), hex(0xFF5A4A), hex(0xFFE93B), hex(0x7FD0FF)]
    static func kop(_ s: CGFloat) -> Font { .custom("Futura-CondensedExtraBold", size: s) }
}

/// Korte tekenhulp: stripvormen met een dikke lijn.
extension GraphicsContext {
    func vorm(_ p: Path, _ c: Color, lijn: CGFloat = 2.5) {
        fill(p, with: .color(c))
        if lijn > 0 { stroke(p, with: .color(Verf.inkt), style: StrokeStyle(lineWidth: lijn, lineCap: .round, lineJoin: .round)) }
    }
    func rond(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ c: Color, lijn: CGFloat = 2.5) {
        vorm(Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2)), c, lijn: lijn)
    }
    func blok(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: Color, r: CGFloat = 0, lijn: CGFloat = 2.5) {
        vorm(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r), c, lijn: lijn)
    }
    func streep(_ pts: [(CGFloat, CGFloat)], _ c: Color, _ w: CGFloat) {
        var p = Path(); p.move(to: CGPoint(x: pts[0].0, y: pts[0].1))
        if pts.count == 3 { p.addQuadCurve(to: CGPoint(x: pts[2].0, y: pts[2].1), control: CGPoint(x: pts[1].0, y: pts[1].1)) }
        else { pts.dropFirst().forEach { p.addLine(to: CGPoint(x: $0.0, y: $0.1)) } }
        stroke(p, with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
    }
    func op(_ x: CGFloat, _ y: CGFloat, draai: Double = 0, schaal: CGFloat = 1) -> GraphicsContext {
        var c = self
        c.translateBy(x: x, y: y); c.rotate(by: .radians(draai)); c.scaleBy(x: schaal, y: schaal)
        return c
    }
}
