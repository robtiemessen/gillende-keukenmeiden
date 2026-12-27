import XCTest
@testable import GillendeKeukenmeiden

final class GillendeKeukenmeidenTests: XCTestCase {
    private func run(_ s: Show, _ seconds: Double, _ each: () -> Void = {}) {
        for _ in 0..<Int(seconds * 60) { s.step(1 / 60); each() }
    }

    func testMeidGiltBlijftInBeeldEnLaatRommelAchter() {
        for seed in 1...30 as ClosedRange<UInt64> {
            let s = Show(seed: seed)
            var events: [Show.Event] = []
            s.onEvent = { events.append($0) }
            s.light(.meid, x: 200, y: 200)
            run(s, 14) {
                for p in s.pieces { XCTAssert((0...s.width).contains(p.x) && (0...Show.height).contains(p.y)) }
            }
            XCTAssertTrue(s.pieces.isEmpty)
            XCTAssertEqual(events.filter { if case .ignite = $0 { true } else { false } }.count, 1)
            XCTAssertEqual(events.filter { if case .pop = $0 { true } else { false } }.count, 1)
            XCTAssertFalse(s.litter.isEmpty)
            XCTAssertEqual(s.caps.count, 1)
        }
    }

    func testVasthoudenGiltLanger() {
        let s = Show(seed: 1)
        s.light(.meid, x: 100, y: 580); s.light(.meid, x: 100, y: 580, hold: 2)
        XCTAssertGreaterThan(s.pieces[1].burn, s.pieces[0].burn + 2)
    }

    func testKoorHeeftVijfStemmenEnMaximumGeldt() {
        let s = Show(seed: 1)
        s.light(.koor, x: 200, y: 580)
        XCTAssertEqual(Set(s.pieces.map(\.pitch)).count, 5)
        for _ in 0..<20 { s.light(.koor, x: 200, y: 580) }
        XCTAssertEqual(s.pieces.count, Show.maxPieces)
    }

    func testVegenMaaktDeStraatSchoon() {
        let s = Show(seed: 2)
        for k in Kind.allCases { s.light(k, x: 200, y: 580) }
        run(s, 15); XCTAssertFalse(s.litter.isEmpty)
        s.sweep(); run(s, 5)
        XCTAssertTrue(s.litter.isEmpty); XCTAssertTrue(s.caps.isEmpty)
    }

    func testAftellenGeeftFeestMetTwaalfSlagen() {
        let s = Show(seed: 3)
        var ticks = 0, bells = 0
        s.onEvent = { if $0 == .tick { ticks += 1 }; if $0 == .bell { bells += 1 } }
        s.toggleMidnight(); run(s, 40)
        XCTAssertEqual(ticks, 10); XCTAssertEqual(bells, 12)
        XCTAssertGreaterThan(s.fired, 15); XCTAssertTrue(s.pieces.isEmpty)
    }

    func testJaarwisselingInNederlandseTijd() {
        let f = ISO8601DateFormatter()
        XCTAssertEqual(Show.nextNewYear(after: f.date(from: "2026-12-26T12:00:00Z")!), f.date(from: "2026-12-31T23:00:00Z")!)
        XCTAssertEqual(Show.nextNewYear(after: f.date(from: "2026-12-31T23:00:01Z")!), f.date(from: "2027-12-31T23:00:00Z")!)
    }

    func testGilIsHoorbaarZonderOversturing() {
        let s = Synth.scream(seconds: 2, pitch: 1, seed: 1)
        XCTAssertEqual(s.count, 88200)
        XCTAssertTrue(s.allSatisfy { $0.isFinite && abs($0) <= 1 })
        let rms = sqrt(s.reduce(0) { $0 + $1 * $1 } / Float(s.count))
        XCTAssertGreaterThan(rms, 0.2)
    }

    /// Meetpunten uit een opname van een echte keukenmeid (seconden na de start, Hz).
    func testGilVolgtDeEchteKeukenmeid() {
        let s = Synth.scream(seconds: 1.2, pitch: 1, seed: 1)
        for (t, hz) in [(0.05, 4000.0), (0.29, 3492), (0.53, 3398), (0.85, 3258), (1.09, 3164)] {
            let n = 1764, a = Int(t * Synth.rate) - n / 2
            let omhoog = (a..<a + n).filter { s[$0] < 0 && s[$0 + 1] >= 0 }.count
            XCTAssertEqual(Double(omhoog) / (Double(n) / Synth.rate), hz, accuracy: hz * 0.025, "op \(t) s")
        }
    }

    func testGilIsKlaarVoorHetLontjeOpIs() {
        let t = Date()
        for i in 0..<5 { _ = Synth.scream(seconds: 3, pitch: 1, seed: UInt64(i)) }
        XCTAssertLessThan(Date().timeIntervalSince(t), 0.7)
    }
}
