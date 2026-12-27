import SwiftUI

/// Tekeningen van het vuurwerk, rond (0,0), punt omhoog.
enum FireworkArt {
    enum Mood { case rustig, zenuwachtig, gillend }

    static func meid(_ c: GraphicsContext, _ mood: Mood, t: Double, bep: Bool = false) {
        let w: CGFloat = bep ? 21 : 15
        let shake = mood == .gillend ? sin(t * 60) * 1.2 : mood == .zenuwachtig ? sin(t * 45) * 0.7 : 0
        let c = c.op(shake, 0)
        // lontje
        c.streep([(0, 28), (7, 34), (2, 40)], Verf.hex(0x7B6A55), 2.5)
        // armen
        let zwaai = mood == .gillend ? sin(t * 34) * 13 : mood == .zenuwachtig ? sin(t * 20) * 3 : 0
        for s in [-1.0, 1.0] as [CGFloat] {
            let hx = s * (w + 15), hy: CGFloat = mood == .rustig ? 18 : -10 + s * zwaai
            for (k, b) in [(Verf.inkt, 9.0), (Verf.blauw, 5.0)] { c.streep([(s * (w - 2), 7), (s * (w + 11), 9), (hx, hy)], k, b) }
            if s > 0 {   // pollepel
                c.streep([(hx, hy + 7), (hx + 5, hy - 16)], Verf.inkt, 6); c.streep([(hx, hy + 7), (hx + 5, hy - 16)], Verf.hex(0xC98B4B), 3)
                c.rond(hx + 6, hy - 19, 5, 6, Verf.hex(0xC98B4B), lijn: 2)
            }
            c.rond(hx, hy, 4.5, 4.5, Verf.huid, lijn: 2)
        }
        // huls: jurk met schort
        c.blok(-w, -26, w * 2, 54, Verf.blauw, r: 6)
        c.fill(Path(CGRect(x: w - 6, y: 2, width: 4.5, height: 23)), with: .color(Verf.inkt.opacity(0.22)))
        var apron = Path()
        apron.move(to: CGPoint(x: -w + 4, y: 5)); apron.addLine(to: CGPoint(x: w - 4, y: 5))
        apron.addLine(to: CGPoint(x: w - 3, y: 23)); apron.addQuadCurve(to: CGPoint(x: -w + 3, y: 23), control: CGPoint(x: 0, y: 30)); apron.closeSubpath()
        c.vorm(apron, Verf.wit, lijn: 1.8)
        c.blok(-5, 12, 10, 7, Verf.wit, r: 2, lijn: 1.5)
        // gezicht
        c.blok(-w, -26, w * 2, 31, Verf.huid, r: 7)
        let red = Verf.hex(0xF2704F)
        c.rond(-w + 5, -7, 3.6, 2.8, red, lijn: 0); c.rond(w - 5, -7, 3.6, 2.8, red, lijn: 0)
        let ex: CGFloat = bep ? 8 : 6
        switch mood {
        case .rustig:
            c.rond(-ex, -14, 1.8, 2.4, Verf.inkt, lijn: 0); c.rond(ex, -14, 1.8, 2.4, Verf.inkt, lijn: 0)
            c.streep([(-5, -5), (0, 0), (5, -5)], Verf.inkt, 2)
        case .zenuwachtig:
            for s in [-1.0, 1.0] as [CGFloat] { c.rond(s * ex, -14, 4.6, 5, .white, lijn: 1.6); c.rond(s * ex, -11, 1.7, 1.9, Verf.inkt, lijn: 0) }
            c.streep([(-6, -3), (-3, -5), (0, -3), (3, -5), (6, -3)], Verf.inkt, 2)
            c.rond(w + 3, -20 + CGFloat(t * 22).truncatingRemainder(dividingBy: 12), 2, 3, Verf.hex(0x9FE0FF), lijn: 1)
        case .gillend:
            for s in [-1.0, 1.0] as [CGFloat] {
                c.rond(s * ex, -18, 4.8, 5.4, .white, lijn: 1.6); c.rond(s * ex + sin(t * 23), -18 + cos(t * 23), 1.4, 1.4, Verf.inkt, lijn: 0)
            }
            let o = 8 + sin(t * 41) * 1.4
            c.rond(0, -2, w * 0.52, o, Verf.hex(0x6E1020), lijn: 2)
            c.rond(0, -2 + o * 0.5, w * 0.3, o * 0.36, red, lijn: 0)
            c.rond(0, -2 - o * 0.62, 1.4, 2.4, red, lijn: 0)       // huig
        }
        // vlechtjes en muts
        for s in [-1.0, 1.0] as [CGFloat] {
            c.rond(s * (w + 2), -13, 4, 5, Verf.hex(0xE59A2C), lijn: 2); c.rond(s * (w + 4), -5, 3, 4, Verf.hex(0xE59A2C), lijn: 2)
        }
        muts(c.op(0, -27), w: w)
    }

    static func muts(_ c: GraphicsContext, w: CGFloat = 15) {
        c.rond(0, -7, w * 0.92, 11, Verf.wit)
        let n = 5
        for i in 0..<n { c.rond(-w + CGFloat(i) * w * 2 / CGFloat(n - 1), 0, 5.4, 5, Verf.wit, lijn: 2) }
        c.fill(Path(roundedRect: CGRect(x: -w, y: -5, width: w * 2, height: 6), cornerRadius: 3), with: .color(Verf.wit))
        c.streep([(-w + 1, -5), (0, -8), (w - 1, -5)], Verf.rood, 2.6)
    }

    static func klapper(_ c: GraphicsContext, t: Double, burning: Bool) {
        let j = burning ? sin(t * 70) * 2.5 : 0
        let c = c.op(0, j)
        c.streep([(26, 6), (36, 12), (42, 4)], Verf.hex(0x7B6A55), 2.5)
        for i in 0..<7 { c.blok(-32 + CGFloat(i) * 9, -10 + (burning ? sin(t * 50 + Double(i) * 2) * 3 : 0), 8, 22, Verf.rood, r: 2, lijn: 2) }
        c.blok(-34, -4, 66, 9, Verf.geel, r: 2, lijn: 2)
    }

    static func pijl(_ c: GraphicsContext, fles: Bool) {
        c.streep([(0, 0), (0, 42)], Verf.inkt, 5); c.streep([(0, 0), (0, 42)], Verf.hex(0xD6A566), 2.4)
        c.blok(-7, -20, 14, 32, Verf.hex(0x1F8A5B), r: 2)
        c.blok(-7, -8, 14, 7, Verf.geel, lijn: 1.6)
        var p = Path(); p.move(to: CGPoint(x: -10, y: -19)); p.addLine(to: CGPoint(x: 0, y: -37)); p.addLine(to: CGPoint(x: 10, y: -19)); p.closeSubpath()
        c.vorm(p, Verf.rood)
        if fles { melkfles(c.op(0, 32)) }
    }
    static func melkfles(_ c: GraphicsContext) {
        var p = Path()
        p.move(to: CGPoint(x: -6, y: -16)); p.addLine(to: CGPoint(x: 6, y: -16)); p.addLine(to: CGPoint(x: 6, y: -8))
        p.addQuadCurve(to: CGPoint(x: 11, y: 3), control: CGPoint(x: 11, y: -4)); p.addLine(to: CGPoint(x: 11, y: 22))
        p.addLine(to: CGPoint(x: -11, y: 22)); p.addLine(to: CGPoint(x: -11, y: 3)); p.addQuadCurve(to: CGPoint(x: -6, y: -8), control: CGPoint(x: -11, y: -4)); p.closeSubpath()
        c.vorm(p, Verf.hex(0xCFEFF2).opacity(0.55), lijn: 2.2)
        c.streep([(-6, 4), (-6, 16)], .white.opacity(0.9), 2)
    }

    static func bloem(_ c: GraphicsContext, spin: Double) {
        var c = c
        c.scaleBy(x: 1, y: 0.62); c.rotate(by: .radians(spin))
        for i in 0..<6 {
            let a = Double(i) * .pi / 3
            c.rond(cos(a) * 12, sin(a) * 12, 8, 8, i % 2 == 0 ? Verf.rood : Verf.geel, lijn: 2)
        }
        c.rond(0, 0, 8, 8, Verf.hex(0x2E9E5B), lijn: 2)
    }

    /// Stilstaand plaatje voor op het schap.
    static func etalage(_ c: GraphicsContext, _ k: Kind, t: Double, picked: Bool) {
        let m: Mood = picked ? .zenuwachtig : .rustig
        switch k {
        case .meid: meid(c, m, t: t)
        case .bep: meid(c.op(0, 0, schaal: 0.88), m, t: t, bep: true)
        case .koor: for i in 0..<3 { meid(c.op(CGFloat(i - 1) * 21, i == 1 ? 5 : -3, schaal: 0.62), m, t: t + Double(i)) }
        case .klapper: klapper(c.op(-3, 0, schaal: 0.86), t: t, burning: false)
        case .pijl: pijl(c.op(0, -4, schaal: 0.9), fles: true)
        case .bloem: bloem(c.op(0, 2, schaal: 1.3), spin: picked ? t * 3 : 0)
        }
    }
}
