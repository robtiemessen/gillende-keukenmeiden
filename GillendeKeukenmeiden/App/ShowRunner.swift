import SwiftUI

/// Koppelt simulatie, geluid, trillingen en scherm.
final class ShowRunner: ObservableObject {
    /// Verandert elk beeld; alleen de straat luistert hiernaar.
    final class Beat: ObservableObject { @Published var n = 0 }
    let beat = Beat(), show = Show()

    @Published var kind: Kind = .meid
    @Published var soundOn = Sound.shared.on { didSet { Sound.shared.on = soundOn } }
    @Published private(set) var total = UserDefaults.standard.integer(forKey: "afgestoken")
    @Published private(set) var feest = false
    @Published private(set) var hint = true

    private var link: CADisplayLink?, last = 0.0, seen = 0, checked = 0.0
    private let knal = UIImpactFeedbackGenerator(style: .heavy), tik = UIImpactFeedbackGenerator(style: .light)

    init() {
        show.onEvent = { [weak self] e in
            Sound.shared.handle(e)
            switch e {
            case .pop(let big, _): self?.knal.impactOccurred(intensity: big ? 1 : 0.6)
            case .ignite, .tick: self?.tik.impactOccurred()
            default: break
            }
        }
    }

    func run() {
        Sound.shared.start()
        guard link == nil else { return }
        last = 0
        let l = CADisplayLink(target: self, selector: #selector(frame))
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
        l.add(to: .main, forMode: .common); link = l
    }
    func halt() { link?.invalidate(); link = nil; show.pressCancel(); Sound.shared.pause() }

    @objc private func frame(_ l: CADisplayLink) {
        if last > 0 { show.step(l.timestamp - last) }
        last = l.timestamp
        beat.n &+= 1
        if show.fired != seen {
            total += show.fired - seen; seen = show.fired
            UserDefaults.standard.set(total, forKey: "afgestoken")
            if hint { hint = false }
        }
        let f = show.countdown != nil || show.party > 0
        if f != feest { feest = f }
        // De echte jaarwisseling telt vanzelf af.
        if l.timestamp - checked > 0.2 {
            checked = l.timestamp
            let now = Date(), left = Show.nextNewYear(after: now).timeIntervalSince(now)
            if left <= 10, left > 1, show.countdown == nil, show.party <= 0 { show.startCountdown(from: left) }
        }
    }
}
