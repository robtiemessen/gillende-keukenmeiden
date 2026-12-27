import SwiftUI

struct RootView: View {
    @EnvironmentObject var r: ShowRunner

    var body: some View {
        VStack(spacing: 0) {
            StageView(beat: r.beat).overlay(alignment: .top) { header }
            Schap()
        }
        .background(Verf.geel.ignoresSafeArea(edges: .bottom))
        .background(Verf.hex(0x0B2438).ignoresSafeArea())
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Gillende\nKeukenmeiden").font(Verf.kop(33)).lineSpacing(-6).foregroundStyle(Verf.geel)
                    .shadow(color: Verf.inkt, radius: 0, x: 2, y: 3)
                TimelineView(.periodic(from: .now, by: 1)) { c in
                    Text(Self.wait(c.date)).font(.system(size: 15, weight: .semibold, design: .rounded)).monospacedDigit().foregroundStyle(Verf.wit)
                }
            }
            .accessibilityElement(children: .combine)
            Spacer()
            Button { r.soundOn.toggle() } label: {
                Image(systemName: r.soundOn ? "speaker.wave.3.fill" : "speaker.slash.fill")
                    .font(.system(size: 18, weight: .bold)).foregroundStyle(Verf.inkt)
                    .frame(width: 46, height: 46).background(Verf.wit, in: Circle()).overlay(Circle().stroke(Verf.inkt, lineWidth: 2.5))
            }
            .accessibilityLabel(r.soundOn ? "Geluid uitzetten" : "Geluid aanzetten")
        }
        .padding(.horizontal, 16).padding(.top, 6)
    }

    static func wait(_ now: Date) -> String {
        let s = Int(Show.nextNewYear(after: now).timeIntervalSince(now)), d = s / 86400
        let clock = String(format: "%d:%02d:%02d", s % 86400 / 3600, s % 3600 / 60, s % 60)
        return d > 0 ? "Nog \(d) \(d == 1 ? "dag" : "dagen") en \(clock)" : "Nog \(clock) tot middernacht"
    }
}

struct StageView: View {
    @EnvironmentObject var r: ShowRunner
    @ObservedObject var beat: ShowRunner.Beat

    var body: some View {
        GeometryReader { g in
            let full = CGSize(width: g.size.width, height: g.size.height + g.safeAreaInsets.top), k = full.height / Show.height
            ZStack {
                StreetBackdrop(size: full).equatable()
                Canvas { c, _ in
                    _ = beat.n
                    var c = c; c.scaleBy(x: k, y: k)
                    SceneArt.draw(c, r.show)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { r.show.pressDown(x: $0.location.x / k, y: $0.location.y / k) }
                .onEnded { _ in r.show.pressUp(r.kind) })
            .onChange(of: full, initial: true) { _, s in r.show.width = max(200, s.width / (s.height / Show.height)) }
            .overlay(alignment: .bottom) {
                if r.hint {
                    Text("Tik op straat of in de lucht.\nVasthouden geeft een langere gil.")
                        .font(.system(size: 16, weight: .bold, design: .rounded)).multilineTextAlignment(.center).foregroundStyle(Verf.inkt)
                        .padding(.horizontal, 16).padding(.vertical, 9)
                        .background(Verf.wit, in: RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(Verf.inkt, lineWidth: 2.5))
                        .padding(.bottom, 14).allowsHitTesting(false)
                }
            }
            .frame(width: full.width, height: full.height)
            .ignoresSafeArea(edges: .top)
            .accessibilityElement()
            .accessibilityLabel("Straat op oudejaarsavond")
            .accessibilityHint("Steekt het gekozen vuurwerk af")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { r.show.light(r.kind, x: r.show.width / 2, y: 250) }
        }
    }
}

/// Stilstaand decor; wordt alleen opnieuw getekend als het formaat verandert.
struct StreetBackdrop: View, Equatable {
    let size: CGSize
    var body: some View {
        Canvas { c, s in
            let k = s.height / Show.height
            var c = c; c.scaleBy(x: k, y: k)
            StreetArt.draw(c, w: s.width / k)
        }
        .drawingGroup()
    }
}

/// Het schap onderin: assortiment, teller en knoppen.
struct Schap: View {
    @EnvironmentObject var r: ShowRunner

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 5) { ForEach(Kind.allCases) { card($0) } }
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Afgestoken: \(r.total)")
                    Text("Vingers: nog 10")
                }
                .font(.system(size: 15, weight: .bold, design: .rounded)).monospacedDigit().foregroundStyle(Verf.inkt)
                .lineLimit(1).minimumScaleFactor(0.75).padding(.horizontal, 4)
                Spacer(minLength: 0)
                Button("Vegen") { r.show.sweep() }.buttonStyle(Knop(fill: Verf.wit, ink: Verf.inkt))
                Button(r.feest ? "Stop" : "12 uur!") { r.show.toggleMidnight() }.buttonStyle(Knop(fill: Verf.rood, ink: Verf.wit))
            }
        }
        .frame(maxWidth: 620)
        .padding(.horizontal, 10).padding(.top, 12).padding(.bottom, 6)
        .frame(maxWidth: .infinity)
        .background(Verf.geel)
        .overlay(alignment: .top) { Rectangle().fill(Verf.inkt).frame(height: 4) }
    }

    private func card(_ k: Kind) -> some View {
        let on = r.kind == k
        return Button { r.kind = k } label: {
            VStack(spacing: 1) {
                TimelineView(.animation(minimumInterval: 1 / 30, paused: !on)) { t in
                    Canvas { c, s in
                        let q = min(s.width / 72, s.height / 90)
                        FireworkArt.etalage(c.op(s.width / 2, s.height / 2 + 3, schaal: q), k, t: t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000), picked: on)
                    }
                }
                .frame(height: 62)
                Text(k.naam).font(.system(size: 13, weight: .bold)).fontWidth(.compressed).lineLimit(1).minimumScaleFactor(0.75).padding(.horizontal, 4)
                    .foregroundStyle(on ? Verf.wit : Verf.inkt).padding(.bottom, 5)
            }
            .frame(maxWidth: .infinity)
            .background(on ? Verf.rood : Verf.wit, in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(Verf.inkt, lineWidth: 2.5))
            .offset(y: on ? -4 : 0)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(k.naam).accessibilityAddTraits(on ? .isSelected : [])
    }
}

struct Knop: ButtonStyle {
    let fill: Color, ink: Color
    func makeBody(configuration c: Configuration) -> some View {
        c.label.font(Verf.kop(21)).foregroundStyle(ink).padding(.horizontal, 17).frame(height: 46)
            .background(fill, in: RoundedRectangle(cornerRadius: 10)).overlay(RoundedRectangle(cornerRadius: 10).stroke(Verf.inkt, lineWidth: 2.5))
            .background(RoundedRectangle(cornerRadius: 10).fill(Verf.inkt).offset(y: c.isPressed ? 0 : 4))
            .offset(y: c.isPressed ? 4 : 0)
    }
}
