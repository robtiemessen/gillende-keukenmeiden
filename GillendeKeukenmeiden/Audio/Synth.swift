import Foundation

/// Alle klanken worden berekend; er zitten geen geluidsbestanden in de app.
enum Synth {
    static let rate = 44100.0
    private static let tau = 2 * Double.pi

    private static func make(_ d: Double, _ g: (Double) -> Double) -> [Float] {
        (0..<Int(d * rate)).map { Float(max(-1, min(1, g(Double($0) / rate)))) }
    }

    /// Toonhoogte, nagemeten aan een opname van een echte keukenmeid: meteen rond 4000 Hz, na een tiende
    /// seconde een duik naar 3530 Hz, en dan gelijkmatig zakkend naar 3090 Hz terwijl de huls leegbrandt.
    static func screamPitch(_ t: Double, of seconds: Double, pitch: Double) -> Double {
        let duik = min(1, max(0, (t - 0.09) / 0.11)), zacht = duik * duik * (3 - 2 * duik)
        let daling = max(0, t - 0.2) / max(0.1, seconds - 0.2)
        return pitch * (4000 - 470 * zacht - 440 * min(1, daling)) * (0.94 + 0.06 * min(1, t / 0.015))
    }

    /// Een bijna zuivere fluittoon met zwakke boventonen (ongeveer -25 dB), een onrustige luidheid (±12%) en
    /// een vleug ruis. `stem` mengt er een hese mensenkeel door, voor Dikke Bep.
    static func scream(seconds: Double, pitch: Double, seed: UInt64, stem: Double = 0) -> [Float] {
        var rng = Seeded(seed)
        let f = (0..<4).map { _ in Double.random(in: 0...6.28, using: &rng) }
        var phase = 0.0, last = 0.0
        return make(seconds) { t in
            let tril = 1 + 0.005 * sin(tau * 8 * t + f[0]) + 0.002 * sin(tau * 38 * t + f[1])
            phase += tau * screamPitch(t, of: seconds, pitch: pitch) * tril / 3 / rate
            if phase > tau { phase -= tau }
            var s = sin(phase * 3) + 0.06 * sin(phase * 6) + 0.05 * sin(phase * 9)
            if stem > 0 {
                let keel = 0.5 * sin(phase) + 0.35 * sin(phase * 2) + 0.3 * sin(phase * 4) + 0.35 * sin(phase * 5)
                s = tanh(s + keel * stem) * (1 - 0.25 * stem * (1 + sin(tau * 65 * t)))
            }
            let onrust = 1 + 0.1 * sin(tau * 10.3 * t + f[1]) + 0.07 * sin(tau * 19 * t + f[2]) + 0.05 * sin(tau * 29 * t + f[3])
            let n = Double.random(in: -1...1, using: &rng), hiss = n - last
            last = n
            let env = min(1, t / 0.02) * pow(max(0, 1 - t / seconds), 0.85) * min(1, (seconds - t) / 0.03)
            return (s * onrust * 0.72 + hiss * 0.03) * env
        }
    }

    static func bang(big: Bool, seed: UInt64 = 3) -> [Float] {
        var rng = Seeded(seed), low = 0.0
        return make(big ? 1.1 : 0.45) { t in
            let n = Double.random(in: -1...1, using: &rng)
            low += (n - low) * (big ? 0.09 : 0.3)
            let k = big ? 6.0 : 15
            return n * exp(-t * 60) * 0.7 + low * exp(-t * k) * 1.8 + sin(tau * (45 * t + 6 * (1 - exp(-t * 14)))) * exp(-t * k) * (big ? 0.8 : 0.3)
        }
    }

    /// Klapperrol: tientallen losse tikken en een paar dikke knallen.
    static func crackle(seconds: Double, seed: UInt64) -> [Float] {
        var rng = Seeded(seed)
        var out = [Float](repeating: 0, count: Int(seconds * rate)), at = 0.0
        while at < seconds - 0.05 {
            let loud = Double.random(in: 0.35...0.9, using: &rng), decay = Double.random(in: 70...150, using: &rng)
            let from = Int(at * rate)
            for i in 0..<Int(0.05 * rate) where from + i < out.count {
                out[from + i] += Float(Double.random(in: -1...1, using: &rng) * loud * exp(-Double(i) / rate * decay))
            }
            at += Double.random(in: 0.018...0.085, using: &rng)
        }
        return out.map { max(-1, min(1, $0)) }
    }

    /// Grondbloem: snorrend tollen dat steeds sneller gaat.
    static func whirr(seconds: Double, seed: UInt64) -> [Float] {
        var rng = Seeded(seed), phase = 0.0, spin = 0.0, last = 0.0
        return make(seconds) { t in
            let p = t / seconds
            spin += tau * (13 + 17 * p) / rate
            phase += tau * (620 + 520 * p) * (1 + 0.12 * sin(spin)) / rate
            let n = Double.random(in: -1...1, using: &rng), hiss = n - last
            last = n
            let env = min(1, t / 0.05) * min(1, (seconds - t) / 0.2)
            return (sin(phase) * 0.22 + sin(phase * 2.01) * 0.1 + hiss * 0.18) * (0.55 + 0.45 * sin(spin)) * env
        }
    }

    static func rocket(seconds: Double, seed: UInt64) -> [Float] {
        var rng = Seeded(seed), phase = 0.0, last = 0.0
        return make(seconds) { t in
            let p = t / seconds
            phase += tau * (1300 + 1500 * p) * (1 + 0.02 * sin(tau * 14 * t)) / rate
            let n = Double.random(in: -1...1, using: &rng), hiss = n - last
            last = n
            return (sin(phase) * 0.3 * p + hiss * 0.34 * (1 - 0.6 * p)) * min(1, t / 0.02) * min(1, (seconds - t) / 0.03)
        }
    }

    static let fuse: [Float] = {
        var rng = Seeded(5), last = 0.0
        return make(0.8) { t in
            let n = Double.random(in: -1...1, using: &rng), h = n - last
            last = n
            return h * (Double.random(in: 0...1, using: &rng) < 0.03 ? 0.5 : 0.09) * min(1, t / 0.05) * min(1, (0.8 - t) / 0.1)
        }
    }()
    static let fizzle: [Float] = {
        var rng = Seeded(6)
        return make(0.7) { t in
            Double.random(in: -0.35...0.35, using: &rng) * exp(-t * 7) + (sin(tau * (420 * t - 250 * t * t)) > 0 ? 0.13 : -0.13) * exp(-t * 4)
        }
    }()
    static let tick: [Float] = make(0.12) { sin(tau * 980 * $0) * exp(-$0 * 42) * 0.6 }
    static let bell: [Float] = make(2.8) { t in
        [(1.0, 1.0, 1.4), (2.0, 0.5, 2.0), (2.4, 0.45, 2.4), (3.0, 0.25, 3.2), (4.5, 0.15, 5)].reduce(0) { $0 + sin(tau * 233 * $1.0 * t) * $1.1 * exp(-t * $1.2) } * 0.34
    }
    static let sweep: [Float] = {
        var rng = Seeded(8), low = 0.0
        return make(2.8) { t in
            let n = Double.random(in: -1...1, using: &rng)
            low += (n - low) * 0.5
            return (n - low) * 0.4 * pow(max(0, sin(tau * 1.8 * t)), 2) * min(1, (2.8 - t) / 0.2)
        }
    }()
}
