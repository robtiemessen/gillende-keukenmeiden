import Foundation

/// De hele straat, zonder UI. Eenheden: de straat is altijd 640 hoog, de breedte volgt het scherm.
final class Show {
    static let height = 640.0, curb = 505.0, maxPieces = 16, maxLitter = 380

    struct Piece {
        let id: Int, kind: Kind
        var x, y: Double
        var heading = 0.0            // 0 = omhoog, met de klok mee
        var t = 0.0
        var fuse: Double, burn: Double
        var burning = false, dud = false
        var scale = 1.0, pitch = 1.0, phase = 0.0
        var target: (x: Double, y: Double)?
        var start: (x: Double, y: Double)
        var progress: Double { burning ? min(1, t / burn) : min(1, t / fuse) }
    }
    enum Matter { case spark, smoke, paper }
    struct Bit { var matter: Matter, x, y, vx, vy, life, span, size: Double, color: Int }
    struct Litter { var x, y, angle: Double, color: Int }
    /// Het mutsje dat na de knal naar beneden dwarrelt.
    struct Cap { var x, y, t, floor, scale: Double }
    struct Bubble { var text: String, who: Who, left: Double }
    enum Who { case buurvrouw, buurman, boa, straat }

    enum Event: Equatable {
        case fuse(id: Int, kind: Kind, seconds: Double, pitch: Double)
        case ignite(id: Int, x: Double)
        case pop(big: Bool, x: Double)
        case fizzle(x: Double)
        case tick, bell, sweep
    }

    var width = 393.0
    var onEvent: (Event) -> Void = { _ in }
    private(set) var pieces: [Piece] = [], bits: [Bit] = [], litter: [Litter] = [], caps: [Cap] = []
    private(set) var bubble: Bubble?
    private(set) var time = 0.0, noise = 0.0, fired = 0
    private(set) var press: (x: Double, y: Double, held: Double)?
    private(set) var boa: Double?          // seconden onderweg
    private(set) var sweeper: Double?      // x-positie van de veger
    private(set) var countdown: Double?    // resterende seconden
    private(set) var party = 0.0           // resterende seconden feest

    private var rng: Seeded
    private var nextID = 0, boaIn = 16.0, chatIn = 2.0, partyIn = 0.0, bells = 0, bellIn = 0.0, lastTick = 0

    init(seed: UInt64 = UInt64.random(in: 1...UInt64.max)) { rng = Seeded(seed) }
    private func rnd(_ r: ClosedRange<Double>) -> Double { .random(in: r, using: &rng) }

    // MARK: Aansteken

    func pressDown(x: Double, y: Double) { if press == nil { press = (x, y, 0) } else { press!.x = x; press!.y = y } }
    func pressCancel() { press = nil }
    func pressUp(_ kind: Kind) {
        guard let p = press else { return }
        press = nil
        light(kind, x: p.x, y: p.y, hold: p.held)
    }

    /// Hoe langer vastgehouden, hoe langer de gil.
    func light(_ kind: Kind, x: Double, y: Double, hold: Double = 0) {
        let sky = y < Self.curb
        let gx = min(max(x, 30), width - 30), gy = sky ? rnd(550...600) : min(max(y, 535), 612)
        let extra = min(max(hold, 0), 2.5)
        let n = kind == .koor ? 5 : 1
        for i in 0..<n where pieces.count < Self.maxPieces {
            let px = min(max(gx + (Double(i) - Double(n - 1) / 2) * 26, 20), width - 20)
            var p = Piece(id: nextID, kind: kind, x: px, y: gy, fuse: 0.75, burn: 2, start: (px, gy))
            nextID += 1
            p.phase = rnd(0...6.28)
            switch kind {
            case .meid: p.burn = rnd(1.2...1.5) + extra * 1.3; p.pitch = rnd(0.94...1.06); p.dud = rnd(0...1) < 0.08
            case .bep: p.burn = 2.6 + extra * 1.3; p.pitch = rnd(0.5...0.58); p.scale = 1.45; p.fuse = 1
            case .koor:
                p.scale = 0.66; p.burn = 1.2 + extra + Double(i) * 0.12; p.fuse = 0.7 + Double(i) * 0.16
                p.pitch = [0.8, 1.0, 1.2, 1.5, 1.6][i]
            case .klapper: p.burn = 2.8 + extra * 1.6
            case .pijl: p.burn = 0.95 + extra * 0.25
            case .bloem: p.burn = 2.6 + extra * 1.4
            }
            if sky || kind == .pijl {
                p.target = (gx, sky ? min(max(y, 85), 400) : rnd(100...210))
            }
            pieces.append(p)
            onEvent(.fuse(id: p.id, kind: kind, seconds: p.burn, pitch: p.pitch))
        }
        fired += 1
    }

    // MARK: Oud en nieuw

    func toggleMidnight() {
        if countdown != nil || party > 0 { countdown = nil; party = 0; bells = 0 } else { startCountdown(from: 10) }
    }
    func startCountdown(from s: Double) {
        guard countdown == nil, party <= 0 else { return }
        countdown = s; lastTick = 0
    }
    func sweep() { if sweeper == nil { sweeper = -40; onEvent(.sweep) } }

    // MARK: Tijdstap

    func step(_ raw: Double) {
        let dt = min(max(raw, 0), 0.05)
        time += dt
        press?.held += dt
        stepClock(dt)
        for i in pieces.indices { advance(&pieces[i], dt) }
        for p in pieces where p.burning && p.t >= p.burn { finish(p) }
        pieces.removeAll { $0.burning && $0.t >= $0.burn }
        stepBits(dt)
        let loud = min(1, Double(pieces.filter(\.burning).count) / 3)
        noise += (loud - noise) * min(1, dt * (loud > noise ? 9 : 2))
        stepPeople(dt)
    }

    private func stepClock(_ dt: Double) {
        if let c = countdown {
            let left = c - dt, n = Int(left.rounded(.up))
            if n != lastTick, n > 0 { lastTick = n; onEvent(.tick) }
            countdown = left
            if left <= 0 {
                countdown = nil; party = 14; partyIn = 0; bells = 12; bellIn = 0
                say("Gelukkig nieuwjaar!", .straat, 5)
            }
        }
        if party > 0 {
            party -= dt; partyIn -= dt
            if partyIn <= 0 {
                partyIn = rnd(0.35...0.75)
                let k: Kind = [.pijl, .pijl, .meid, .meid, .bep, .bloem, .klapper, .koor].randomElement(using: &rng)!
                light(k, x: rnd(30...(width - 30)), y: k == .bloem || k == .klapper ? rnd(540...610) : rnd(90...330), hold: rnd(0...0.8))
            }
        }
        if bells > 0 {
            bellIn -= dt
            if bellIn <= 0 { bells -= 1; bellIn = 1.15; onEvent(.bell) }
        }
    }

    private func advance(_ p: inout Piece, _ dt: Double) {
        p.t += dt
        guard p.burning else {
            if rnd(0...1) < dt * 45 { spark(p.x + rnd(-2...2), p.y + 2, rnd(-50...50), rnd(-70...10), 0.25, 1.8, 0) }
            guard p.t >= p.fuse else { return }
            if p.dud {     // blindganger: even niks, en dan toch
                p.dud = false; p.t = 0; p.fuse = 1.5
                onEvent(.fizzle(x: p.x / width)); say("Hè? Blindganger!", .straat, 1.4)
                for _ in 0..<6 { smoke(p.x, p.y - 10, 9) }
            } else {
                p.burning = true; p.t = 0
                onEvent(.ignite(id: p.id, x: p.x / width))
                for _ in 0..<8 { smoke(p.x + rnd(-14...14), p.y, 9) }
            }
            return
        }
        switch p.kind {
        case .meid, .bep, .koor:
            var turn = sin(p.t * 5 + p.phase) * 4.5 + sin(p.t * 11.3 + p.phase * 2) * 5.5
            let mx = 34.0
            if p.t < 0.45, let t = p.target {
                turn = steer(p, to: t) * 9
            } else if p.x < mx || p.x > width - mx || p.y < 105 || p.y > 455 {
                turn = steer(p, to: (width / 2, 270)) * 8
            } else if p.t < 0.3 { turn *= 0.3 }
            p.heading += turn * dt
            let v = (p.kind == .bep ? 250.0 : 350) * min(1, 0.35 + p.t * 3)
            p.x = min(max(p.x + sin(p.heading) * v * dt, 16), width - 16)
            p.y = min(max(p.y - cos(p.heading) * v * dt, 80), 600)
            let tx = p.x - sin(p.heading) * 30 * p.scale, ty = p.y + cos(p.heading) * 30 * p.scale
            for _ in 0..<2 {
                spark(tx, ty, -sin(p.heading) * 130 + rnd(-45...45), cos(p.heading) * 130 + rnd(-45...45), rnd(0.25...0.6), rnd(1.4...3.2) * p.scale, 0)
            }
            if rnd(0...1) < dt * 22 { smoke(tx, ty, 6 * p.scale) }
        case .pijl:
            let q = min(1, p.t / p.burn), e = 1 - pow(1 - q, 1.7), t = p.target ?? (p.x, 120)
            p.heading = atan2(t.x - p.start.x, p.start.y - t.y) + sin(p.t * 30) * 0.05
            p.x = p.start.x + (t.x - p.start.x) * e; p.y = p.start.y + (t.y - p.start.y) * e
            for _ in 0..<2 { spark(p.x, p.y + 18, rnd(-18...18), rnd(50...150), rnd(0.2...0.5), rnd(1.4...2.8), 0) }
        case .klapper:
            if rnd(0...1) < dt * 17 {
                let bx = p.x + rnd(-36...36), by = p.y + rnd(-16...6)
                for _ in 0..<7 { spark(bx, by, rnd(-150...150), rnd(-190...30), rnd(0.12...0.3), rnd(1.5...3.4), 0) }
                for _ in 0..<2 { paper(bx, by) }
                smoke(bx, by, 10)
            }
        case .bloem:
            p.heading += dt * 17
            p.x = min(max(p.start.x + sin(p.t * 2.3 + p.phase) * 26 - sin(p.phase) * 26, 20), width - 20)
            p.y = min(max(p.start.y + cos(p.t * 3.1) * 8 - 8, 530), 615)
            let color = 1 + Int(p.progress * 2.99)
            for k in 0..<4 {
                let a = p.heading + Double(k) * .pi / 2, v = rnd(110...190)
                spark(p.x, p.y, cos(a) * v, sin(a) * v * 0.5 - 12, rnd(0.25...0.5), rnd(1.6...3), color)
            }
        }
    }

    private func steer(_ p: Piece, to t: (x: Double, y: Double)) -> Double {
        var d = atan2(t.x - p.x, p.y - t.y) - p.heading
        d = atan2(sin(d), cos(d))
        return min(max(d, -1.2), 1.2)
    }

    private func finish(_ p: Piece) {
        switch p.kind {
        case .meid, .bep, .koor:
            let n = p.kind == .koor ? 14 : 26
            for _ in 0..<n { let a = rnd(0...6.28), v = rnd(40...230) * p.scale; spark(p.x, p.y, cos(a) * v, sin(a) * v, rnd(0.25...0.7), rnd(1.6...3.6), 0) }
            for _ in 0..<(p.kind == .koor ? 5 : 12) { paper(p.x, p.y) }
            for _ in 0..<5 { smoke(p.x + rnd(-8...8), p.y + rnd(-8...8), 12 * p.scale) }
            caps.append(Cap(x: p.x, y: p.y, t: p.phase, floor: rnd(535...615), scale: p.scale))
            if caps.count > 24 { caps.removeFirst() }
            onEvent(.pop(big: p.kind == .bep, x: p.x / width))
        case .pijl:
            let c = 1 + Int(rnd(0...3.99))
            for i in 0..<64 {
                let a = Double(i) / 64 * 2 * .pi, ring = i % 2 == 0, v = (ring ? 165.0 : 95) * rnd(0.88...1.1)
                spark(p.x, p.y, cos(a) * v, sin(a) * v, rnd(0.9...1.5), rnd(2...3.6), ring ? c : 0)
            }
            for _ in 0..<5 { paper(p.x, p.y) }
            onEvent(.pop(big: true, x: p.x / width))
        case .klapper:
            for _ in 0..<16 { paper(p.x + rnd(-20...20), p.y) }
            onEvent(.pop(big: true, x: p.x / width))
        case .bloem:
            for _ in 0..<6 { smoke(p.x, p.y, 10) }
        }
    }

    private func spark(_ x: Double, _ y: Double, _ vx: Double, _ vy: Double, _ s: Double, _ size: Double, _ c: Int) {
        if bits.count < 900 { bits.append(Bit(matter: .spark, x: x, y: y, vx: vx, vy: vy, life: s, span: s, size: size, color: c)) }
    }
    private func smoke(_ x: Double, _ y: Double, _ size: Double) {
        let s = rnd(1.1...2.4)
        if bits.count < 700 { bits.append(Bit(matter: .smoke, x: x, y: y, vx: rnd(-10...18), vy: rnd(-28 ... -6), life: s, span: s, size: size, color: 0)) }
    }
    private func paper(_ x: Double, _ y: Double) {
        bits.append(Bit(matter: .paper, x: x, y: y, vx: rnd(-90...90), vy: rnd(-150...20), life: 9, span: rnd(525...632), size: rnd(3...6), color: rnd(0...1) < 0.8 ? 0 : 1))
    }

    private func stepBits(_ dt: Double) {
        for i in bits.indices {
            bits[i].life -= dt
            bits[i].x += bits[i].vx * dt; bits[i].y += bits[i].vy * dt
            switch bits[i].matter {
            case .spark: bits[i].vy += 130 * dt; bits[i].vx *= 1 - 1.4 * dt; bits[i].vy *= 1 - 1.4 * dt
            case .smoke: bits[i].size += 9 * dt
            case .paper:
                bits[i].vx = bits[i].vx * (1 - 1.8 * dt) + sin(time * 5 + bits[i].span) * 50 * dt
                bits[i].vy += (75 - bits[i].vy) * 2.2 * dt
                // Bij papier is `span` de hoogte waarop het op straat landt.
                if bits[i].y >= bits[i].span {
                    litter.append(Litter(x: bits[i].x, y: bits[i].span, angle: rnd(0...3.14), color: bits[i].color))
                    bits[i].life = 0
                }
            }
        }
        bits.removeAll { $0.life <= 0 }
        if litter.count > Self.maxLitter { litter.removeFirst(litter.count - Self.maxLitter) }
        for i in caps.indices where caps[i].y < caps[i].floor {
            caps[i].t += dt; caps[i].y += 62 * dt; caps[i].x += cos(caps[i].t * 2.6) * 42 * dt
        }
    }

    // MARK: Buurtbewoners

    func say(_ s: String, _ w: Who, _ seconds: Double = 2.6) { bubble = Bubble(text: s, who: w, left: seconds) }

    private func stepPeople(_ dt: Double) {
        if bubble != nil { bubble!.left -= dt; if bubble!.left <= 0 { bubble = nil } }
        chatIn -= dt
        if chatIn <= 0, noise > 0.25, bubble == nil, countdown == nil {
            chatIn = rnd(4...8)
            if rnd(0...1) < 0.5 {
                say(["Kan dat gegil wat zachter?!", "Ik heb nét de oliebollen in het vet!", "Denk om m'n vitrage!", "Dat is zeker die van Tiemessen weer."].randomElement(using: &rng)!, .buurvrouw)
            } else {
                say(["Vroeger gilden ze harder.", "Nog ééntje dan!", "Niet in m'n brievenbus, hè!", "Dat was pas vuurwerk."].randomElement(using: &rng)!, .buurman)
            }
        }
        if let b = boa {
            let n = b + dt
            if b < 3.5, n >= 3.5 { say("Ho! Vuurwerk is verboden!", .boa, 2.3) }
            if b < 6, n >= 6 { say("O, het is een app. Gaat u door.", .boa, 2.6) }
            boa = n > 12.5 ? nil : n
        } else if countdown == nil, party <= 0 {
            boaIn -= dt
            if boaIn <= 0 { boaIn = 55; boa = 0 }
        }
        if let s = sweeper {
            let n = s + dt * max(150, width / 2.8)
            litter.removeAll { $0.x < n + 26 }
            caps.removeAll { $0.x < n + 26 && $0.y >= $0.floor }
            sweeper = n > width + 50 ? nil : n
        }
    }

    /// De boa wandelt binnen, blijft midden op de stoep staan en wandelt weer weg.
    var boaX: Double? {
        guard let b = boa else { return nil }
        let mid = width * 0.6
        if b < 3.5 { return width + 40 - (width + 40 - mid) * b / 3.5 }
        if b < 8.8 { return mid }
        return mid - (mid + 50) * (b - 8.8) / 3.7
    }

    /// Eerstvolgende jaarwisseling, Nederlandse tijd.
    static func nextNewYear(after d: Date) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Amsterdam")!
        return cal.date(from: DateComponents(year: cal.component(.year, from: d) + 1, month: 1, day: 1))!
    }
}

/// Voorspelbaar toeval, zodat tests en geluiden herhaalbaar zijn (SplitMix64).
struct Seeded: RandomNumberGenerator {
    private var s: UInt64
    init(_ seed: UInt64) { s = seed }
    mutating func next() -> UInt64 {
        s &+= 0x9E3779B97F4A7C15
        var z = s
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
