import SwiftUI
import AVFoundation

// Gebruik: zie preview.sh. Argument 1 = uitvoermap, 2 = pad van het icoon.
@MainActor func png(_ size: CGSize, _ path: String, scale: CGFloat = 1, _ draw: @escaping (GraphicsContext) -> Void) {
    let r = ImageRenderer(content: Canvas { c, _ in draw(c) }.frame(width: size.width, height: size.height))
    r.scale = scale; r.isOpaque = true
    try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
MainActor.assumeIsolated {
    let out = CommandLine.arguments[1]
    png(CGSize(width: 1024, height: 1024), CommandLine.arguments[2]) { c in
        c.fill(Path(CGRect(x: 0, y: 0, width: 1024, height: 1024)), with: .color(Verf.geel))
        for i in 0..<12 {
            var p = Path(); let a = Double(i) * .pi / 6
            p.move(to: CGPoint(x: 512, y: 540)); p.addLine(to: CGPoint(x: 512 + cos(a) * 900, y: 540 + sin(a) * 900)); p.addLine(to: CGPoint(x: 512 + cos(a + 0.26) * 900, y: 540 + sin(a + 0.26) * 900)); p.closeSubpath()
            c.fill(p, with: .color(Verf.rood))
        }
        FireworkArt.meid(c.op(500, 560, draai: 0.16, schaal: 9.6), .gillend, t: 0.035)
    }
    let s = Show(seed: 11); s.width = 393
    func go(_ t: Double) { for _ in 0..<Int(t * 60) { s.step(1 / 60) } }
    @MainActor func snap(_ n: String) { png(CGSize(width: 393, height: 640), "\(out)/\(n).png", scale: 2) { StreetArt.draw($0, w: 393); SceneArt.draw($0, s) } }
    s.light(.klapper, x: 280, y: 600); s.light(.meid, x: 110, y: 560); s.light(.pijl, x: 230, y: 150); go(0.6); snap("1-lontjes")
    go(1.0); s.light(.meid, x: 250, y: 200, hold: 1); s.light(.koor, x: 200, y: 250); go(1.5); snap("2-gillen")
    go(5); s.light(.bep, x: 250, y: 590); s.light(.bloem, x: 100, y: 590); go(1.8); snap("3-bep-bloem")
    go(10); snap("4-boa"); s.sweep(); go(1.2); snap("5-vegen")
    s.toggleMidnight(); go(7); snap("6-aftellen"); go(6); snap("7-feest")

    // Afbeelding bij gedeelde links van de webversie (web/beeld/delen.png).
    let d = Show(seed: 11); d.width = 1200 / (630 / 640.0)
    d.light(.koor, x: 640, y: 300); d.light(.klapper, x: 600, y: 600); d.light(.meid, x: 900, y: 250); d.light(.bep, x: 420, y: 330)
    for _ in 0..<115 { d.step(1 / 60) }
    png(CGSize(width: 1200, height: 630), "\(out)/delen.png") { c in
        var c = c; c.scaleBy(x: 630.0 / 640, y: 630.0 / 640)
        StreetArt.draw(c, w: d.width); SceneArt.draw(c, d)
        for (x, col) in [(4.0, Verf.inkt), (0, Verf.geel)] { c.draw(Text("Gillende Keukenmeiden").font(Verf.kop(92)).foregroundColor(col), at: CGPoint(x: 540 + x, y: 78 + x * 1.5)) }
    }

    var mix = [Float]()
    for (p, d) in [(1.0, 1.25), (1.04, 1.35), (0.97, 3.5), (0.54, 2.6)] {
        mix += Synth.scream(seconds: d, pitch: p, seed: 4, stem: p < 0.7 ? 1 : 0) + (p < 0.7 ? Synth.bang(big: true) : Synth.bang(big: false).map { $0 * 0.4 }) + [Float](repeating: 0, count: 15000)
    }
    let f = AVAudioFormat(standardFormatWithSampleRate: Synth.rate, channels: 1)!, b = AVAudioPCMBuffer(pcmFormat: f, frameCapacity: AVAudioFrameCount(mix.count))!
    b.frameLength = b.frameCapacity; for i in mix.indices { b.floatChannelData![0][i] = mix[i] * 0.7 }
    try! AVAudioFile(forWriting: URL(fileURLWithPath: "\(out)/gillen.wav"), settings: [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: Synth.rate, AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 16]).write(from: b)
}
