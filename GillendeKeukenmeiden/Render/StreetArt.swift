import SwiftUI

/// Alles wat stilstaat: lucht, skyline, grachtenpandjes, straat en oliebollenkraam.
enum StreetArt {
    struct House { let x, w, h: CGFloat, gable, look: Int }
    private static let looks: [(UInt32, UInt32)] = [(0x9C3B2C, 0x1F5B4A), (0x35606B, 0xB3392B), (0xC98A3C, 0x22455C), (0x74302B, 0xD8A02E), (0x4B6B4A, 0x7A2A24)]

    static func houses(_ w: CGFloat) -> [House] {
        var out: [House] = [], x: CGFloat = -26, i = 0
        let widths: [CGFloat] = [94, 88, 100, 90, 96], heights: [CGFloat] = [196, 238, 182, 224, 206]
        while x < w + 10 {
            out.append(House(x: x, w: widths[i % 5], h: heights[i % 5], gable: i % 4, look: i % 5))
            x += widths[i % 5]; i += 1
        }
        return out
    }
    static func windows(_ h: House) -> [CGRect] {
        let top = CGFloat(Show.curb) - h.h, ww = h.w * 0.27, floors = Int((h.h - 88) / 50)
        return (0..<floors).flatMap { f in
            [0.16, 0.57].map { CGRect(x: h.x + h.w * $0, y: top + 14 + CGFloat(f) * 50, width: ww, height: 35) }
        }
    }
    static func moon(_ w: CGFloat) -> CGPoint { CGPoint(x: w - 62, y: 168) }

    static func draw(_ c: GraphicsContext, w: CGFloat) {
        let curb = CGFloat(Show.curb), H = CGFloat(Show.height)
        c.fill(Path(CGRect(x: 0, y: 0, width: w, height: H)), with: .linearGradient(
            Gradient(colors: [Verf.hex(0x0B2438), Verf.hex(0x17506A), Verf.hex(0xD98B55)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: curb - 60)))
        var r = Seeded(31)
        for _ in 0..<Int(w / 7) {
            let s = CGFloat.random(in: 0.7...1.6, using: &r)
            c.rond(.random(in: 0...w, using: &r), .random(in: 0...250, using: &r), s, s, .white.opacity(0.7), lijn: 0)
        }
        skyline(c, w)
        for h in houses(w) { house(c, h) }
        // stoep, band en klinkers
        c.fill(Path(CGRect(x: 0, y: curb, width: w, height: H - curb)), with: .color(Verf.hex(0x53423F)))
        c.fill(Path(CGRect(x: 0, y: curb, width: w, height: 14)), with: .color(Verf.hex(0x9FA3A0)))
        c.fill(Path(CGRect(x: 0, y: curb + 14, width: w, height: 5)), with: .color(Verf.hex(0x5E6463)))
        var y = curb + 26, row = 0
        while y < H {
            var x: CGFloat = row % 2 == 0 ? -8 : 6
            while x < w {
                let shade = [0x614D48, 0x5A4642, 0x6B544C][Int.random(in: 0...2, using: &r)]
                c.blok(x, y, 26, 9, Verf.hex(UInt32(shade)), r: 2, lijn: 0); x += 29
            }
            y += 12; row += 1
        }
    }

    private static func skyline(_ c: GraphicsContext, _ w: CGFloat) {
        let k = Verf.hex(0x28596B), base = CGFloat(Show.curb)
        var p = Path()   // kerktoren
        let tx = w * 0.405
        p.addRect(CGRect(x: tx, y: 215, width: 30, height: base - 215))
        p.move(to: CGPoint(x: tx - 4, y: 215)); p.addLine(to: CGPoint(x: tx + 15, y: 138)); p.addLine(to: CGPoint(x: tx + 34, y: 215)); p.closeSubpath()
        c.fill(p, with: .color(k))
        c.rond(tx + 15, 232, 9, 9, Verf.licht.opacity(0.8), lijn: 0)
        var m = Path()   // molen
        let mx = w * 0.66
        m.move(to: CGPoint(x: mx - 15, y: 222)); m.addLine(to: CGPoint(x: mx + 15, y: 222)); m.addLine(to: CGPoint(x: mx + 26, y: base)); m.addLine(to: CGPoint(x: mx - 26, y: base)); m.closeSubpath()
        m.addEllipse(in: CGRect(x: mx - 15, y: 208, width: 30, height: 26))
        c.fill(m, with: .color(k))
        for i in 0..<4 {
            let b = c.op(mx, 222, draai: Double(i) * .pi / 2 + 0.5)
            b.streep([(0, 0), (0, -62)], k, 3); b.fill(Path(CGRect(x: 0, y: -60, width: 11, height: 46)), with: .color(k.opacity(0.75)))
        }
    }

    private static func house(_ c: GraphicsContext, _ h: House) {
        let base = CGFloat(Show.curb), top = base - h.h, (wall, door) = looks[h.look], cx = h.x + h.w / 2
        var g = Path()
        switch h.gable {
        case 0:  // trapgevel
            for i in 0..<4 { let d = CGFloat(i) * h.w * 0.12; g.addRect(CGRect(x: h.x + d, y: top - 13 * CGFloat(i + 1), width: h.w - d * 2, height: 14)) }
        case 1:  // halsgevel
            g.addRect(CGRect(x: cx - 19, y: top - 40, width: 38, height: 42))
            g.move(to: CGPoint(x: h.x, y: top)); g.addQuadCurve(to: CGPoint(x: cx - 19, y: top - 34), control: CGPoint(x: cx - 20, y: top - 2)); g.addLine(to: CGPoint(x: cx - 19, y: top)); g.closeSubpath()
            g.move(to: CGPoint(x: h.x + h.w, y: top)); g.addQuadCurve(to: CGPoint(x: cx + 19, y: top - 34), control: CGPoint(x: cx + 20, y: top - 2)); g.addLine(to: CGPoint(x: cx + 19, y: top)); g.closeSubpath()
        case 2:  // klokgevel
            g.move(to: CGPoint(x: h.x, y: top + 1))
            g.addCurve(to: CGPoint(x: cx, y: top - 46), control1: CGPoint(x: h.x + 26, y: top - 4), control2: CGPoint(x: cx - 34, y: top - 46))
            g.addCurve(to: CGPoint(x: h.x + h.w, y: top + 1), control1: CGPoint(x: cx + 34, y: top - 46), control2: CGPoint(x: h.x + h.w - 26, y: top - 4)); g.closeSubpath()
        default: // puntgevel
            g.move(to: CGPoint(x: h.x, y: top + 1)); g.addLine(to: CGPoint(x: cx, y: top - 50)); g.addLine(to: CGPoint(x: h.x + h.w, y: top + 1)); g.closeSubpath()
        }
        c.vorm(g, Verf.hex(wall), lijn: 5); c.fill(g, with: .color(Verf.hex(wall)))
        c.blok(h.x, top, h.w, h.h, Verf.hex(wall))
        c.blok(h.x + 1.5, top - 3, h.w - 3, 6, Verf.wit, r: 2, lijn: 1.6)
        c.rond(cx, top - 18, 7, 7, Verf.raam, lijn: 1.8)
        var r = Seeded(UInt64(h.look + 7))
        for _ in 0..<16 { c.blok(h.x + .random(in: 5...(h.w - 16), using: &r), top + .random(in: 8...(h.h - 8), using: &r), 9, 3, .black.opacity(0.14), r: 1, lijn: 0) }
        for q in windows(h) {
            c.blok(q.minX - 3, q.minY - 3, q.width + 6, q.height + 6, Verf.wit, r: 2, lijn: 1.6)
            c.fill(Path(q), with: .color(Verf.raam)); c.blok(q.minX - 5, q.maxY + 2, q.width + 10, 5, Verf.wit, r: 1, lijn: 1.4)
        }
        // voordeur met brievenbus, en een voorraam
        c.blok(h.x + 12, base - 62, 29, 62, Verf.wit, r: 3, lijn: 2); c.blok(h.x + 16, base - 48, 21, 48, Verf.hex(door), r: 1, lijn: 1.6)
        c.blok(h.x + 16, base - 58, 21, 8, Verf.licht, r: 1, lijn: 1.4); c.blok(h.x + 21, base - 27, 11, 4, Verf.geel, r: 1, lijn: 1)
        c.blok(h.x + 50, base - 54, h.w - 60, 36, Verf.wit, r: 2, lijn: 2)
        c.fill(Path(CGRect(x: h.x + 54, y: base - 50, width: h.w - 68, height: 28)), with: .color(Verf.licht))
        c.streep([(h.x + 54, base - 49), (h.x + 54 + (h.w - 68) / 2, base - 38), (h.x + h.w - 14, base - 49)], .white, 3)
    }

    static func kraam(_ c: GraphicsContext) {
        c.blok(-48, -96, 5, 96, Verf.wit, lijn: 2); c.blok(43, -96, 5, 96, Verf.wit, lijn: 2)
        c.fill(Path(CGRect(x: -43, y: -84, width: 86, height: 50)), with: .color(Verf.hex(0xFFE3A0)))
        // bakker
        c.rond(4, -52, 11, 12, Verf.huid, lijn: 2); c.blok(-9, -42, 27, 14, Verf.wit, r: 4, lijn: 2)
        c.blok(-6, -76, 20, 15, Verf.wit, r: 6, lijn: 2)
        c.rond(0, -54, 1.4, 1.8, Verf.inkt, lijn: 0); c.rond(8, -54, 1.4, 1.8, Verf.inkt, lijn: 0); c.streep([(-3, -47), (4, -51), (11, -47)], Verf.hex(0x7A4A22), 3.4)
        c.blok(-52, -36, 104, 38, Verf.rood, r: 3)
        for i in 0..<5 { c.rond(-36 + CGFloat(i) * 11, -39, 6.4, 5.6, Verf.hex(0xB06A2C), lijn: 1.8); c.rond(-38 + CGFloat(i) * 11, -41, 1.8, 1.2, .white, lijn: 0) }
        for i in 0..<6 {
            var p = Path(); let x = -54 + CGFloat(i) * 18
            p.move(to: CGPoint(x: x + 4, y: -104)); p.addLine(to: CGPoint(x: x + 18, y: -104)); p.addLine(to: CGPoint(x: x + 18, y: -86))
            p.addQuadCurve(to: CGPoint(x: x, y: -86), control: CGPoint(x: x + 9, y: -76)); p.closeSubpath()
            c.vorm(p, i % 2 == 0 ? Verf.rood : Verf.wit, lijn: 2)
        }
        c.draw(Text("OLIEBOLLEN").font(Verf.kop(17)).foregroundColor(Verf.wit), at: CGPoint(x: 0, y: -16))
    }
}
