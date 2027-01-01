import MetalKit
import SwiftUI

final class Studio: ObservableObject {
    unowned let c: Controller
    var window: NSWindow?
    @Published var revision = 0
    @Published var selection = 0
    @Published var tab = 0
    var avatars: [NSImage] = []
    var crops: [NSImage] = []
    let subtitles = [
        "Raven & crimson tear", "Samehada scales", "Linked Rinnegan", "Swinging pendant", "Gravity wave",
        "Flytrap leaves", "Kamui rain", "Puppet threads", "White serpent", "Clay bird", "Living stitches",
        "Paper bloom",
    ]
    init(_ controller: Controller) {
        c = controller
        if let url = Bundle.main.url(forResource: "Plate", withExtension: "png"),
            let src = CGImageSourceCreateWithURL(url as CFURL, nil),
            let plate = CGImageSourceCreateImageAtIndex(src, 0, nil)
        {
            for p in Director.heads {
                func crop(_ w: CGFloat, _ h: CGFloat) -> NSImage {
                    let x = min(1672 - w, max(0, CGFloat(p.x) - w / 2))
                    let y = min(941 - h, max(0, CGFloat(p.y) - h / 2))
                    let r = CGRect(x: x, y: y, width: w, height: h).applying(
                        CGAffineTransform(scaleX: CGFloat(plate.width) / 1672, y: CGFloat(plate.height) / 941))
                    return NSImage(cgImage: plate.cropping(to: r) ?? plate, size: NSSize(width: w, height: h))
                }
                avatars.append(crop(144, 144))
                crops.append(crop(500, 186))
            }
        }
    }
    func show() {
        if window == nil {
            let w = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 814, height: 646),
                styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false
            w.title = "Rainlight Studio"
            w.appearance = NSAppearance(named: .darkAqua)
            w.titlebarAppearsTransparent = true
            w.backgroundColor = NSColor(srgbRed: 0.055, green: 0.056, blue: 0.073, alpha: 1)
            w.contentView = NSHostingView(rootView: StudioView(m: self))
            w.center()
            window = w
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    func save(_ value: Tuning) {
        c.director.tuning[selection] = value
        c.director.updateTiming()
        c.preferences.set(try? JSONEncoder().encode(c.director.tuning), forKey: "tuning.v6")
        revision += 1
    }
    func run(_ n: Int) {
        let item = NSMenuItem()
        item.tag = n
        c.runStory(item)
        window?.orderOut(nil)
    }
    func change(_ key: String, _ v: Any) {
        c.preferences.set(v, forKey: key)
        switch key {
        case "signatureLevel", "unmarked":
            c.options = PlaybackOptions(c.preferences)
            revision += 1
        default:
            c.policy()
            c.rebuild()
        }
        if c.paused { c.surface?.draw() }
    }
}
private let ruby = Color(red: 0.94, green: 0.20, blue: 0.244)
private let silver = Color(red: 0.66, green: 0.67, blue: 0.73)
struct StudioView: View {
    @ObservedObject var m: Studio
    var c: Controller { m.c }
    var db: UserDefaults { c.preferences }
    var id: Int { m.selection }
    var profile: Tuning { c.director.tuning[id] }
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "cloud.moon.rain.fill").font(.system(size: 25)).foregroundStyle(ruby)
                Text("RAINLIGHT").font(.system(size: 16, weight: .heavy, design: .rounded)).tracking(2)
                Text("06").font(.system(size: 11, weight: .medium, design: .monospaced)).foregroundStyle(silver)
                Spacer()
                ForEach(0..<4, id: \.self) { i in
                    Button(["Cast", "Scene", "Mac", "Signature"][i]) { m.tab = i }
                        .buttonStyle(.plain).font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(m.tab == i ? Color.white : silver)
                        .padding(.horizontal, 13).padding(.vertical, 9)
                        .background(m.tab == i ? ruby.opacity(0.25) : Color.clear, in: Capsule())
                }
            }.padding(.horizontal, 26).frame(height: 62)
            Divider()
            if m.tab == 0 {
                cast
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        if m.tab == 1 { scene }
                        if m.tab == 2 { mac }
                        if m.tab == 3 { signature }
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(32)
                }
            }
            Divider()
            HStack {
                Circle().fill(c.paused ? Color.orange : Color.mint).frame(width: 6, height: 6)
                Text(c.paused ? "Paused" : "Live").fontWeight(.medium)
                Text("·  Blood Moon   ·   Steady rain")
                    .foregroundStyle(silver)
                Spacer()
                Button(c.paused ? "Resume" : "Pause") { c.pause() }.buttonStyle(.plain)
            }.font(.system(size: 12)).padding(.horizontal, 25).frame(height: 42)
        }.frame(width: 814, height: 646).background(Color(red: 0.055, green: 0.056, blue: 0.073)).tint(ruby)
            .preferredColorScheme(.dark)
    }
    var cast: some View {
        HStack(spacing: 0) {
            VStack(spacing: 2) {
                ForEach(0..<12, id: \.self) { i in
                    Button {
                        m.selection = i
                    } label: {
                        HStack(spacing: 12) {
                            if m.avatars.count == 12 {
                                Image(nsImage: m.avatars[i]).resizable().scaledToFill().frame(
                                    width: 31, height: 31
                                ).clipShape(Circle())
                                    .overlay(Circle().stroke(id == i ? ruby : .clear, lineWidth: 1.5))
                            }
                            Text(c.characterNames[i]).font(
                                .system(size: 13, weight: id == i ? .semibold : .regular))
                            Spacer()
                            if id == i { Image(systemName: "chevron.right").foregroundStyle(ruby) }
                        }.padding(.horizontal, 12).frame(height: 41).background(
                            id == i ? ruby.opacity(0.17) : Color.clear, in: RoundedRectangle(cornerRadius: 8)
                        ).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }.padding(.horizontal, 12).frame(width: 207).frame(maxHeight: .infinity).background(
                Color.white.opacity(0.022))
            Divider()
            VStack(alignment: .leading, spacing: 13) {
                ZStack(alignment: .bottomLeading) {
                    if m.crops.count == 12 {
                        Image(nsImage: m.crops[id]).resizable().scaledToFill().frame(width: 550, height: 187)
                            .clipped()
                    }
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.82)], startPoint: .center, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(c.characterNames[id]).font(.system(size: 26, weight: .bold, design: .rounded))
                        Text(m.subtitles[id]).font(.system(size: 13, weight: .medium)).foregroundStyle(
                            .white.opacity(0.78))
                    }.padding(16)
                }.frame(width: 550, height: 187).clipShape(RoundedRectangle(cornerRadius: 14))
                HStack {
                    Text("Character motion").font(.headline)
                    Spacer()
                    Button("Reset") { m.save(Tuning()) }.buttonStyle(.plain).foregroundStyle(silver)
                }
                slider("Intensity", profile.level, 0...1.5, 0.05, false) { v in
                    var p = profile
                    p.level = v
                    m.save(p)
                }
                slider("Chance per turn", profile.chance, 0...1, 0.05, false) { v in
                    var p = profile
                    p.chance = v
                    m.save(p)
                }
                slider("Duration", profile.seconds, 2...10, 0.5, true) { v in
                    var p = profile
                    p.seconds = v
                    m.save(p)
                }
                Text("Chance applies to automatic turns. Hover and manual playback are always available.")
                    .foregroundStyle(silver).font(.caption)
                Divider()
                HStack(spacing: 16) {
                    Button {
                        c.audition(id)
                        m.window?.orderOut(nil)
                    } label: {
                        Label("Play on desktop", systemImage: "play.fill").frame(width: 155)
                    }.buttonStyle(.borderedProminent)
                    Button {
                        m.run(100 + id)
                        m.window?.orderOut(nil)
                    } label: {
                        Label("Secret scene", systemImage: "sparkles")
                    }.buttonStyle(.bordered)
                    Spacer()
                    Toggle(
                        "Visible",
                        isOn: Binding(
                            get: { c.hiddenParts & (1 << id) == 0 },
                            set: { _ in
                                let item = NSMenuItem()
                                item.tag = id
                                c.togglePart(item)
                            })
                    ).toggleStyle(.switch).controlSize(.small)
                }.controlSize(.large)
            }.padding(.horizontal, 27)
        }.frame(maxHeight: .infinity)
    }
    func slider(
        _ title: String, _ value: Float, _ range: ClosedRange<Float>, _ step: Float, _ time: Bool,
        _ set: @escaping (Float) -> Void
    ) -> some View {
        HStack(spacing: 12) {
            Text(title).frame(width: 136, alignment: .leading)
            Slider(value: Binding(get: { value }, set: set), in: range, step: step)
            Text(time ? String(format: "%.1f s", value) : String(format: "%.0f%%", value * 100)).font(
                .system(size: 13, weight: .medium, design: .monospaced)
            ).frame(width: 66, alignment: .trailing)
        }.frame(height: 34)
    }
    func enabled(_ label: String, _ key: String, positive: Bool = false) -> some View {
        Toggle(
            label,
            isOn: Binding(get: { db.bool(forKey: key) == positive }, set: { m.change(key, $0 == positive) })
        ).toggleStyle(.switch).controlSize(.small)
    }
    func heading(_ title: String, _ note: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 25, weight: .bold, design: .rounded))
            Text(note).foregroundStyle(silver).font(.system(size: 13))
        }
    }
    @ViewBuilder var scene: some View {
        heading("Blood Moon", "The crimson moon, cinematic color and steady rain stay the same around the clock.")
        enabled("Automatic scenes", "disableEvents")
        Divider()
        Text("Interactions").font(.headline)
        HStack {
            Button("Itachi × Tobi") { m.run(80) }
            Button("Nagato × Pain") { m.run(81) }
            Button("Pressure wave") { m.run(2) }
            Button("Detonation") { m.run(33) }
            Button("Crow flight") { m.run(83) }
        }
    }
    @ViewBuilder var mac: some View {
        heading(
            "Mac responses", "Triggers run locally. Rainlight never reads typed text, documents or window titles."
        )
        HStack(spacing: 23) {
            enabled("System events", "disableReactions")
            enabled("Charger & unlock", "disableMac")
            enabled("Hover", "disableHover")
            enabled("Secrets", "disableSecrets")
        }
        Divider()
        Text("Focus").font(.headline)
        HStack {
            enabled("Quiet mode", "quietManual", positive: true)
            Spacer()
            Text(c.focusSource).foregroundStyle(silver)
            Button("Connect Focus") { c.authorizeFocus() }
        }
        Text("Quiet mode slows character motion and lowers the frame rate. Focus sync requires macOS to share its status.").font(
            .caption
        ).foregroundStyle(silver)
        Divider()
        Text("Test an event").font(.headline)
        HStack {
            Button("VS Code / Codex") { m.run(84) }
            Button("Desktop") { m.run(85) }
            Button("Full charge") { m.run(86) }
            Button("Idle") { m.run(87) }
        }
        Text("City lights dim below 20% battery. The idle sequence begins after five minutes without input.")
            .foregroundStyle(silver)
        Text("Hold the pointer over a face for three seconds. Move away before trying again.").foregroundStyle(
            silver)
    }
    @ViewBuilder var signature: some View {
        heading("Personal details", "Local time, a sign in the skyline and a small seal beside the red cloud.")
        HStack(spacing: 26) {
            ForEach(0..<3, id: \.self) { i in
                Toggle(
                    ["RAIN", "Tower clock", "Rain seal"][i],
                    isOn: Binding(
                        get: { db.integer(forKey: "unmarked") & (1 << i) == 0 },
                        set: { _ in m.change("unmarked", db.integer(forKey: "unmarked") ^ (1 << i)) })
                ).toggleStyle(.switch).controlSize(.small)
            }
        }
        slider("Visibility", db.object(forKey: "signatureLevel") as? Float ?? 1, 0...1, 0.05, false) {
            m.change("signatureLevel", $0)
        }
        Divider()
        let b = Anniversary(db)
        HStack {
            enabled("Birthday scene", "skipBirthday")
            Spacer()
            Button("Play birthday") { m.run(89) }
        }
        Picker(
            "Calendar",
            selection: Binding(
                get: { b.solar },
                set: { (v: Bool) in
                    (v ? Anniversary(true) : Anniversary()).save(db)
                    m.revision += 1
                })
        ) {
            Text("Gregorian").tag(false)
            Text("Persian").tag(true)
        }.pickerStyle(.segmented)
        HStack {
            Picker(
                "Month",
                selection: Binding(
                    get: { b.month },
                    set: { v in
                        var next = b
                        next.month = v
                        next.day = min(next.day, next.maxDay)
                        next.save(db)
                        m.revision += 1
                    })
            ) {
                ForEach(1...12, id: \.self) { i in
                    Text(
                        b.solar
                            ? [
                                "Farvardin", "Ordibehesht", "Khordad", "Tir", "Mordad", "Shahrivar", "Mehr",
                                "Aban", "Azar", "Dey", "Bahman", "Esfand",
                            ][i - 1]
                            : [
                                "January", "February", "March", "April", "May", "June", "July", "August",
                                "September", "October", "November", "December",
                            ][i - 1]
                    ).tag(i)
                }
            }
            Picker(
                "Day",
                selection: Binding(
                    get: { b.day },
                    set: { v in
                        var next = b
                        next.day = v
                        next.save(db)
                        m.revision += 1
                    })
            ) {
                ForEach(1...b.maxDay, id: \.self) { i in Text(String(i)).tag(i) }
            }
        }
        Text("Only the month and day are used. The selected calendar sets the annual anniversary.")
            .foregroundStyle(silver)
    }
}

extension Controller {
    func inspectStudio() {
        let model = Studio(self)
        studio = model
        precondition(model.avatars.count == 12)
        let w = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 814, height: 646), styleMask: [.borderless],
            backing: .buffered, defer: false)
        w.appearance = NSAppearance(named: .darkAqua)
        let v = NSHostingView(rootView: StudioView(m: model))
        w.contentView = v
        for i in 0..<4 {
            model.tab = i
            RunLoop.main.run(until: Date().addingTimeInterval(0.18))
            v.layoutSubtreeIfNeeded()
            guard let bitmap = v.bitmapImageRepForCachingDisplay(in: v.bounds) else { exit(3) }
            v.cacheDisplay(in: v.bounds, to: bitmap)
            let url = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent(
                "studio-\(i).png")
            try! bitmap.representation(using: .png, properties: [:])!.write(to: url)
            print(i, v.bounds, bitmap.pixelsWide, bitmap.pixelsHigh)
        }
        exit(0)
    }
}
