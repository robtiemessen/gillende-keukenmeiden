import AVFoundation

final class Sound {
    static let shared = Sound()
    private let engine = AVAudioEngine()
    private let bus = AVAudioMixerNode(), reverb = AVAudioUnitReverb()
    private let limiter = AVAudioUnitEffect(audioComponentDescription: AudioComponentDescription(
        componentType: kAudioUnitType_Effect, componentSubType: kAudioUnitSubType_PeakLimiter,
        componentManufacturer: kAudioUnitManufacturer_Apple, componentFlags: 0, componentFlagsMask: 0))
    private var voices: [AVAudioPlayerNode] = [], next = 0
    private let format = AVAudioFormat(standardFormatWithSampleRate: Synth.rate, channels: 1)!
    private let work = DispatchQueue(label: "geluid", qos: .userInitiated)
    private var ready: [Int: AVAudioPCMBuffer] = [:]     // per stuk vuurwerk, klaar vóór het lontje op is
    private var fixed: [String: AVAudioPCMBuffer] = [:]
    private var started = false

    var on: Bool { didSet { UserDefaults.standard.set(on, forKey: "geluid"); bus.outputVolume = on ? 1 : 0 } }

    private init() {
        UserDefaults.standard.register(defaults: ["geluid": true])
        on = UserDefaults.standard.bool(forKey: "geluid")
    }

    func start() {
        guard !started else { return resume() }
        started = true
        // Het geluid is de hele grap, dus ook hoorbaar met de stilteschakelaar om. Uitzetten kan in de app.
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        engine.attach(bus); engine.attach(reverb); engine.attach(limiter)
        reverb.loadFactoryPreset(.mediumHall); reverb.wetDryMix = 16
        for _ in 0..<24 {
            let v = AVAudioPlayerNode()
            engine.attach(v); engine.connect(v, to: bus, format: format); voices.append(v)
        }
        let stereo = AVAudioFormat(standardFormatWithSampleRate: Synth.rate, channels: 2)!
        engine.connect(bus, to: reverb, format: stereo)
        engine.connect(reverb, to: limiter, format: stereo)
        engine.connect(limiter, to: engine.mainMixerNode, format: stereo)
        bus.outputVolume = on ? 1 : 0
        let nc = NotificationCenter.default
        nc.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { [weak self] _ in self?.resume() }
        nc.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] n in
            if n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.ended.rawValue { self?.resume() }
        }
        work.async { [self] in
            let all = ["fuse": Synth.fuse, "fizzle": Synth.fizzle, "tick": Synth.tick, "bell": Synth.bell, "sweep": Synth.sweep,
                       "pop": Synth.bang(big: false), "boom": Synth.bang(big: true)].compactMapValues { buffer($0) }
            DispatchQueue.main.async { self.fixed = all }
        }
        resume()
    }

    func resume() {
        guard started, !engine.isRunning else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
    }
    func pause() {
        voices.forEach { $0.stop() }
        ready.removeAll()
        engine.pause()
    }

    func handle(_ e: Show.Event) {
        switch e {
        case let .fuse(id, kind, seconds, pitch):
            play(fixed["fuse"], 0, 0.35)
            work.async { [self] in
                let seed = UInt64(id + 1), s: [Float]
                switch kind {
                case .meid, .bep, .koor: s = Synth.scream(seconds: seconds, pitch: pitch, seed: seed, stem: kind == .bep ? 1 : 0)
                case .klapper: s = Synth.crackle(seconds: seconds, seed: seed)
                case .pijl: s = Synth.rocket(seconds: seconds, seed: seed)
                case .bloem: s = Synth.whirr(seconds: seconds, seed: seed)
                }
                let b = buffer(s)
                DispatchQueue.main.async { self.ready[id] = b }
            }
        case let .ignite(id, x): play(ready.removeValue(forKey: id), x * 2 - 1, 0.6)
        case let .pop(big, x): play(fixed[big ? "boom" : "pop"], x * 2 - 1, big ? 0.8 : 0.25)   // een echte meid eindigt met een zacht plofje
        case let .fizzle(x): play(fixed["fizzle"], x * 2 - 1, 0.7)
        case .tick: play(fixed["tick"], 0, 0.7)
        case .bell: play(fixed["bell"], 0.2, 0.6)
        case .sweep: play(fixed["sweep"], 0, 0.6)
        }
    }

    private func play(_ b: AVAudioPCMBuffer?, _ pan: Double, _ volume: Float) {
        guard on, engine.isRunning, let b else { return }
        // Liefst een vrije stem; anders de oudste.
        let i = (0..<voices.count).map { (next + $0) % voices.count }.first { !voices[$0].isPlaying } ?? next
        next = (i + 1) % voices.count
        let v = voices[i]
        v.stop(); v.pan = Float(max(-0.8, min(0.8, pan))); v.volume = volume
        v.scheduleBuffer(b, at: nil, options: [], completionCallbackType: .dataPlayedBack) { [weak v] _ in
            DispatchQueue.main.async { if let v, v.isPlaying { v.tag(done: b) } }
        }
        current[ObjectIdentifier(v)] = b
        v.play()
    }
    fileprivate var current: [ObjectIdentifier: AVAudioPCMBuffer] = [:]

    private func buffer(_ s: [Float]) -> AVAudioPCMBuffer? {
        guard let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(s.count)) else { return nil }
        b.frameLength = b.frameCapacity
        s.withUnsafeBufferPointer { b.floatChannelData![0].update(from: $0.baseAddress!, count: s.count) }
        return b
    }
}

private extension AVAudioPlayerNode {
    /// Een speler blijft "aan" na het laatste buffer. Stop hem alleen als er intussen niets nieuws op staat.
    func tag(done b: AVAudioPCMBuffer) {
        guard Sound.shared.current[ObjectIdentifier(self)] === b else { return }
        stop()
    }
}
