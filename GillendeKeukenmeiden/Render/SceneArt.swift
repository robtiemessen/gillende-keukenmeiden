import SwiftUI

/// Alles wat beweegt, getekend vanuit de simulatie.
enum SceneArt {
    static func draw(_ c: GraphicsContext, _ s: Show) {
        let w = CGFloat(s.width), t = s.time
        moon(c, w, s)
        neighbours(c, w, s)
        StreetArt.kraam(c.op(66, CGFloat(Show.curb) + 8))
        for i in 0..<4 {   // damp van de oliebollen
            let q = (t * 0.35 + Double(i) / 4).truncatingRemainder(dividingBy: 1)
            c.rond(48 + sin(q * 7 + Double(i)) * 5, CGFloat(Show.curb) - 34 - q * 38, 3 + q * 5, 3 + q * 5, .white.opacity(0.4 * (1 - q)), lijn: 0)
        }
        for l in s.litter {
            c.op(l.x, l.y, draai: l.angle).blok(-3, -1.8, 6, 3.6, l.color == 0 ? Verf.papier : Verf.wit, lijn: 0)
        }
        for m in s.caps where m.y >= m.floor { FireworkArt.muts(c.op(m.x, m.y, schaal: 0.8 * m.scale)) }
        dog(c.op(w - 46, CGFloat(Show.curb) + 26), t, s.noise)
        if let x = s.boaX { boa(c.op(x, CGFloat(Show.curb) + 32), t, walking: !(3.5..<8.8).contains(s.boa ?? 0)) }
        for b in s.bits where b.matter == .smoke {
            c.rond(b.x, b.y, b.size, b.size, Verf.hex(0xDCE3E4).opacity(0.2 * b.life / b.span), lijn: 0)
        }
        for p in s.pieces { piece(c, p, t) }
        for b in s.bits {
            if b.matter == .spark {
                let a = min(1, b.life / b.span * 1.6)
                var q = Path(); q.move(to: CGPoint(x: b.x, y: b.y)); q.addLine(to: CGPoint(x: b.x - b.vx * 0.045, y: b.y - b.vy * 0.045))
                c.stroke(q, with: .color(Verf.vonk[b.color].opacity(a)), style: StrokeStyle(lineWidth: b.size, lineCap: .round))
            } else if b.matter == .paper {
                c.op(b.x, b.y, draai: b.life * 6).blok(-b.size / 2, -1.8, b.size, 3.6, b.color == 0 ? Verf.papier : Verf.wit, lijn: 0)
            }
        }
        for m in s.caps where m.y < m.floor { FireworkArt.muts(c.op(m.x, m.y, draai: sin(m.t * 2.6) * 0.45, schaal: 0.8 * m.scale)) }
        if let x = s.sweeper { sweeper(c.op(x, 590), t) }
        if let p = s.press { match(c.op(p.x, p.y), min(1, p.held / 2.5), t) }
        if let b = s.bubble { bubble(c, w, s, b) }
        if let n = s.countdown {
            let k = Int(n.rounded(.up)), q = n - Double(k) + 1
            let d = c.op(w / 2, 285, schaal: 1 + 0.22 * q)
            for (dx, dy, col) in [(5, 6, Verf.inkt), (0, 0, Verf.geel)] as [(CGFloat, CGFloat, Color)] {
                d.draw(Text("\(max(k, 1))").font(Verf.kop(190)).foregroundColor(col), at: CGPoint(x: dx, y: dy))
            }
        }
    }

    private static func piece(_ c: GraphicsContext, _ p: Show.Piece, _ t: Double) {
        let lift: CGFloat = p.burning ? 0 : -30 * p.scale
        switch p.kind {
        case .meid, .bep, .koor:
            FireworkArt.meid(c.op(p.x, p.y + lift, draai: p.heading, schaal: p.scale * (p.kind == .bep ? 0.85 : 1)), p.burning ? .gillend : .zenuwachtig, t: t + p.phase, bep: p.kind == .bep)
        case .klapper: FireworkArt.klapper(c.op(p.x, p.y - 8), t: t, burning: p.burning)
        case .pijl:
            if p.burning { FireworkArt.melkfles(c.op(p.start.x, p.start.y - 20)); FireworkArt.pijl(c.op(p.x, p.y, draai: p.heading), fles: false) }
            else { FireworkArt.pijl(c.op(p.x, p.y - 52), fles: true) }
        case .bloem: FireworkArt.bloem(c.op(p.x, p.y - 6), spin: p.heading)
        }
    }

    private static func moon(_ c: GraphicsContext, _ w: CGFloat, _ s: Show) {
        let p = StreetArt.moon(w), n = s.noise, m = c.op(p.x + sin(s.time * 50) * n * 1.3, p.y)
        m.rond(0, 0, 33, 33, Verf.hex(0xFFE9A8), lijn: 0)
        m.rond(-14, -15, 5, 5, Verf.hex(0xEBCB78), lijn: 0); m.rond(17, 18, 4, 4, Verf.hex(0xEBCB78), lijn: 0)
        if n > 0.3 {
            for q in [-1.0, 1.0] as [CGFloat] { m.streep([(q * 14, -9), (q * 7, -5), (q * 14, -1)].map { ($0.0, $0.1) } + [(q * 14, -1)], Verf.inkt, 2.6) }
            m.streep([(-9, 13), (-4, 9), (0, 13), (4, 9), (9, 13)], Verf.inkt, 2.6)
        } else {
            m.streep([(-15, -5), (-10, -1), (-5, -5)], Verf.inkt, 2.4); m.streep([(5, -5), (10, -1), (15, -5)], Verf.inkt, 2.4)
            m.streep([(-6, 9), (0, 14), (6, 9)], Verf.inkt, 2.4)
        }
    }

    // MARK: Buren

    private static func spots(_ w: CGFloat) -> (CGRect, CGRect) {
        let h = StreetArt.houses(w)
        return (StreetArt.windows(h[1])[1], StreetArt.windows(h[3])[0])
    }
    private static func neighbours(_ c: GraphicsContext, _ w: CGFloat, _ s: Show) {
        let (a, b) = spots(w)
        for (i, h) in StreetArt.houses(w).enumerated() {
            for (j, q) in StreetArt.windows(h).enumerated() where q != a && q != b {
                let need = Double((i * 7 + j * 5) % 11) / 11
                if (i + j * 2) % 5 == 0 || s.noise > 0.25 + need * 0.7 || s.party > 0 { lamp(c, q) }
            }
        }
        for (q, vrouw) in [(a, true), (b, false)] {
            lamp(c, q, bars: false)
            var k = c; k.clip(to: Path(CGRect(x: q.minX - 14, y: q.minY - 20, width: q.width + 28, height: q.height + 20)))
            let up = 8 - s.noise * 8
            let f = k.op(q.midX + sin(s.time * 40) * s.noise, q.maxY - 14 + up)
            f.blok(-13, 8, 26, 20, vrouw ? Verf.hex(0xE77E9B) : Verf.hex(0x6FA7C9), r: 6, lijn: 2)
            f.rond(0, 0, 10.5, 11.5, Verf.huid, lijn: 2)
            if vrouw {
                for (x, y) in [(-9, -7), (-3, -12), (4, -12), (10, -7)] as [(CGFloat, CGFloat)] { f.rond(x, y, 4.6, 3.8, Verf.hex(0x58B7B0), lijn: 1.6) }
            } else {
                var m = Path(); m.move(to: CGPoint(x: -11, y: -5)); m.addQuadCurve(to: CGPoint(x: 17, y: -8), control: CGPoint(x: 0, y: -31)); m.addLine(to: CGPoint(x: 11, y: -5)); m.closeSubpath()
                f.vorm(m, Verf.wit, lijn: 1.8); f.rond(17, -7, 3.4, 3.4, Verf.rood, lijn: 1.5)
                f.streep([(-6, 4), (0, 1), (6, 4)], Verf.hex(0x8C8C88), 3.4)
            }
            if s.noise > 0.3 {
                f.streep([(-6, -3), (-2, -1)], Verf.inkt, 2); f.streep([(6, -3), (2, -1)], Verf.inkt, 2)
                if vrouw { f.rond(0, 6, 3, 3.4, Verf.hex(0x6E1020), lijn: 1.4) }
                for x in [-11.0, 11.0] as [CGFloat] { f.rond(x, 2, 4, 5, Verf.huid, lijn: 1.8) }   // handen op de oren
            } else {
                f.rond(-4, -1, 1.4, 1.8, Verf.inkt, lijn: 0); f.rond(4, -1, 1.4, 1.8, Verf.inkt, lijn: 0)
                if vrouw { f.streep([(-3, 6), (3, 6)], Verf.inkt, 1.6) }
            }
        }
    }
    private static func lamp(_ c: GraphicsContext, _ q: CGRect, bars: Bool = true) {
        c.fill(Path(q), with: .color(Verf.licht))
        if bars { c.streep([(q.midX, q.minY), (q.midX, q.maxY)], Verf.wit, 2.4); c.streep([(q.minX, q.minY + 12), (q.maxX, q.minY + 12)], Verf.wit, 2.4) }
    }

    private static func dog(_ c: GraphicsContext, _ t: Double, _ noise: Double) {
        let bruin = Verf.hex(0xC58A4E)
        c.streep([(17, -6), (26, -10), (25 + sin(t * 9) * 4, -20)], Verf.inkt, 7); c.streep([(17, -6), (26, -10), (25 + sin(t * 9) * 4, -20)], bruin, 3.4)
        c.blok(-8, -22, 27, 22, bruin, r: 10); c.blok(-7, -7, 7, 9, bruin, r: 3, lijn: 2); c.blok(11, -7, 7, 9, bruin, r: 3, lijn: 2)
        let h = c.op(-8, -30 + sin(t * 5) * (0.8 + noise * 1.5))
        h.blok(-15, -12, 27, 23, bruin, r: 10); h.rond(-13, 3, 7, 5.6, Verf.wit, lijn: 2); h.rond(-18, 1, 2.8, 2.2, Verf.inkt, lijn: 0)
        h.rond(-8, -5, 1.7, 2, Verf.inkt, lijn: 0)
        // gehoorbescherming, natuurlijk
        h.streep([(4, 0), (0, -31), (-4, -12)], Verf.inkt, 6); h.streep([(4, 0), (0, -31), (-4, -12)], Verf.geel, 3)
        h.rond(5, 0, 6.4, 7.6, Verf.rood, lijn: 2.2)
    }

    private static func legs(_ c: GraphicsContext, _ t: Double, _ walking: Bool, _ k: Color) {
        for s in [-1.0, 1.0] as [CGFloat] {
            let q = walking ? sin(t * 9) * 8 * s : 0
            c.streep([(s * 5, -26), (s * 6 + q, -3)], Verf.inkt, 11); c.streep([(s * 5, -26), (s * 6 + q, -4)], k, 6.5)
            c.blok(s * 6 + q - 8, -5, 13, 6, Verf.inkt, r: 3, lijn: 0)
        }
    }
    private static func boa(_ c: GraphicsContext, _ t: Double, walking: Bool) {
        let c = c.op(0, walking ? -abs(sin(t * 9)) * 2.5 : 0), d = Verf.hex(0x1F3A5A)
        legs(c, t, walking, d)
        c.blok(-15, -62, 30, 38, d, r: 9)
        c.fill(Path(CGRect(x: -14, y: -44, width: 28, height: 6)), with: .color(Verf.hex(0xDDF24A)))
        c.draw(Text("BOA").font(Verf.kop(10)).foregroundColor(.white), at: CGPoint(x: 0, y: -51))
        c.rond(0, -73, 12, 13, Verf.huid); c.rond(-5, -74, 1.6, 2, Verf.inkt, lijn: 0); c.rond(3, -74, 1.6, 2, Verf.inkt, lijn: 0)
        c.streep([(-8, -67), (-1, -71), (6, -67)], Verf.hex(0x7A4A22), 4)
        c.blok(-14, -91, 27, 12, d, r: 5); c.streep([(-19, -79), (10, -79)], Verf.inkt, 4)
        // bonnenboekje
        c.streep([(12, -52), (20, -40), (-2, -38)], Verf.inkt, 9); c.streep([(12, -52), (20, -40), (-2, -38)], d, 5)
        c.op(-6, -33, draai: -0.2).blok(-7, -9, 14, 17, Verf.wit, r: 1, lijn: 2)
    }
    private static func sweeper(_ c: GraphicsContext, _ t: Double) {
        legs(c, t, true, Verf.hex(0x6A7F45))
        c.blok(-14, -60, 28, 36, Verf.hex(0xF07B22), r: 9); c.rond(0, -72, 11, 12, Verf.huid)
        c.rond(5, -73, 1.6, 2, Verf.inkt, lijn: 0); c.streep([(-1, -66), (4, -63), (8, -67)], Verf.inkt, 2)
        c.blok(-12, -89, 24, 13, Verf.rood, r: 6); c.rond(0, -90, 4, 4, Verf.wit, lijn: 2)
        let b = c.op(20, -34, draai: -0.45 + sin(t * 11) * 0.22)
        b.streep([(0, -26), (0, 28)], Verf.inkt, 6); b.streep([(0, -26), (0, 28)], Verf.hex(0xD6A566), 3)
        b.blok(-12, 27, 25, 12, Verf.hex(0xE0B04A), r: 3, lijn: 2)
        c.streep([(6, -50), (16, -48), (20, -38)], Verf.inkt, 9); c.streep([(6, -50), (16, -48), (20, -38)], Verf.hex(0xF07B22), 5)
    }

    /// Lucifer onder de vinger; de vlam groeit mee met het vasthouden.
    private static func match(_ c: GraphicsContext, _ q: Double, _ t: Double) {
        c.streep([(4, 8), (26, 44)], Verf.inkt, 7); c.streep([(4, 8), (26, 44)], Verf.hex(0xE7C48D), 4)
        let h = 16 + q * 46 + sin(t * 30) * 2, b = 7 + q * 13
        for (k, col) in [(1.0, Verf.hex(0xF26A1E)), (0.6, Verf.geel)] {
            var p = Path(); p.move(to: CGPoint(x: sin(t * 17) * 3, y: -h * k))
            p.addQuadCurve(to: CGPoint(x: 0, y: 11), control: CGPoint(x: b * 2 * k, y: 5)); p.addQuadCurve(to: CGPoint(x: sin(t * 17) * 3, y: -h * k), control: CGPoint(x: -b * 2 * k, y: 5))
            c.vorm(p, col, lijn: k == 1 ? 2.5 : 0)
        }
    }

    private static func bubble(_ c: GraphicsContext, _ w: CGFloat, _ s: Show, _ b: Show.Bubble) {
        let (vr, man) = spots(w), at: CGPoint
        switch b.who {
        case .buurvrouw: at = CGPoint(x: vr.midX, y: vr.minY - 12)
        case .buurman: at = CGPoint(x: man.midX, y: man.minY - 16)
        case .boa: at = CGPoint(x: s.boaX ?? w / 2, y: CGFloat(Show.curb) - 68)
        case .straat: at = CGPoint(x: w / 2, y: 190)
        }
        let big = b.who == .straat
        let txt = c.resolve(Text(b.text).font(Verf.kop(big ? 27 : 17)).foregroundColor(Verf.inkt))
        let m = txt.measure(in: CGSize(width: min(w - 60, 210), height: 200)), bw = m.width + 24, bh = m.height + 16
        let x = min(max(at.x - bw / 2, 10), w - bw - 10), r = CGRect(x: x, y: at.y - bh - 12, width: bw, height: bh)
        if !big {
            let tx = min(max(at.x, r.minX + 18), r.maxX - 18)
            var p = Path(); p.move(to: CGPoint(x: tx - 8, y: r.maxY - 3)); p.addLine(to: CGPoint(x: at.x, y: r.maxY + 13)); p.addLine(to: CGPoint(x: tx + 8, y: r.maxY - 3)); p.closeSubpath()
            c.vorm(p, Verf.wit)
        }
        c.vorm(Path(roundedRect: r, cornerRadius: 13), big ? Verf.geel : Verf.wit)
        if !big { c.fill(Path(roundedRect: r.insetBy(dx: 2, dy: 2), cornerRadius: 11), with: .color(Verf.wit)) }
        c.draw(txt, in: CGRect(x: r.minX + 12, y: r.minY + 8, width: m.width + 1, height: m.height + 1))
    }
}
