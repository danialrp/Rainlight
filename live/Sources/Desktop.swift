import AppKit
import IOKit.ps
import MetalKit

final class Canvas: MTKView {
    override var isOpaque: Bool { false }
}
final class Controller: NSObject, NSApplicationDelegate, MTKViewDelegate, NSWindowDelegate {
    let engine: Engine
    var panel: NSWindow?
    var item: NSStatusItem!
    var surface: Canvas?
    var mode: Scene = .akatsuki
    var cursorX: Float = 0
    var environment = 63 & ~UserDefaults.standard.integer(forKey: "disabledEnvironment")
    let layerNames = [
        "Moon & Clouds", "Village Lights", "Rolling Fog", "Rain Gusts", "Rooftop Splashes", "Passing Crows",
    ]
    var onDesktop = false
    var paused = false
    var clock: Float = 0
    let director = Director()
    let reactions = Responses()
    var studio: Studio?
    func refreshPanel() { studio?.revision += 1 }
    @objc func openStudio() {
        if studio == nil { studio = Studio(self) }
        studio?.show()
    }
    func audition(_ id: Int) {
        if !effects { toggleCast() }
        if mode != .akatsuki { show(desktop: true, mode: .akatsuki) }
        hiddenParts &= ~(1 << id)
        director.audition(pair: id / 2, solo: id)
        paused = false
        visibility()
        rebuild()
    }
    var cursorY: Float = 0
    var lastUnlock: Double = -30
    let preferences = UserDefaults.standard
    var responsive: Bool { !preferences.bool(forKey: "disableMac") }
    var activeCast: Bool { effects && mode == .akatsuki }
    let toggles = [
        ("Breathing & Blinks", "disableLife"), ("Automatic Events", "disableEvents"),
        ("Character Hover", "disableHover"), ("Charger & Unlock", "disableMac"),
    ]
    var effects = !UserDefaults.standard.bool(forKey: "muteCast")
    var previous = CACurrentMediaTime()
    var options = PlaybackOptions(.standard)
    let characterNames = [
        "Itachi", "Kisame", "Nagato", "Hidan", "Pain", "Zetsu", "Tobi", "Sasori", "Orochimaru", "Deidara",
        "Kakuzu", "Konan",
    ]
    var hiddenParts = 0
    var battery = false
    var sleep = false
    var test = false
    var ticks = 0
    var timer: Timer?
    init(_ engine: Engine) { self.engine = engine }
    func applicationDidFinishLaunching(_ notification: Notification) {
        if !test && CommandLine.arguments.contains("--connect-focus") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.authorizeFocus() }
        }
        director.tuning = Tuning.load(preferences)
        director.playAutomatic()
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "cloud.rain.fill", accessibilityDescription: "Rainlight")
        item.button?.toolTip = "Rainlight"
        let nc = NSWorkspace.shared.notificationCenter
        nc.addObserver(
            self, selector: #selector(sleepNow), name: NSWorkspace.screensDidSleepNotification, object: nil)
        nc.addObserver(
            self, selector: #selector(wakeUp), name: NSWorkspace.screensDidWakeNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(screenChanged), name: NSApplication.didChangeScreenParametersNotification,
            object: nil)
        nc.addObserver(
            self, selector: #selector(unlockNotice(_:)), name: NSWorkspace.sessionDidBecomeActiveNotification,
            object: nil)
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(unlockNotice(_:)), name: Notification.Name("com.apple.screenIsUnlocked"),
            object: nil)
        nc.addObserver(
            self, selector: #selector(activated(_:)), name: NSWorkspace.didLaunchApplicationNotification,
            object: nil)
        nc.addObserver(
            self, selector: #selector(activated(_:)), name: NSWorkspace.didActivateApplicationNotification,
            object: nil)
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.policy() }
        timer?.tolerance = 0.1
        if test {
            show(desktop: true, mode: .akatsuki)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [self] in
                guard let w = panel, let v = surface else { exit(2) }
                print(
                    "desktop=\(w.frame) drawable=\(v.drawableSize) level=\(w.level.rawValue) ignoresMouse=\(w.ignoresMouseEvents) frames=\(ticks) GPU=\(engine.gpu.name)"
                )
                precondition(
                    w.ignoresMouseEvents && w.level.rawValue < Int(CGWindowLevelForKey(.desktopIconWindow)))
                precondition(w.level.rawValue > Int(CGWindowLevelForKey(.desktopWindow)) && !w.isOpaque)
                precondition(v.drawableSize.width > 0 && v.drawableSize.height > 0)
                pause()
                precondition(v.isPaused)
                sleepNow()
                pause()
                precondition(v.isPaused)
                wakeUp()
                panel?.orderOut(nil)
                NSApp.terminate(nil)
            }
        } else {
            show(desktop: !CommandLine.arguments.contains("--preview"), mode: .akatsuki)
        }
    }
    func show(desktop: Bool, mode: Scene) {
        guard let screen = NSScreen.screens.first else { return }
        surface?.isPaused = true
        surface?.delegate = nil
        panel?.delegate = nil
        panel?.close()
        onDesktop = desktop
        self.mode = mode
        let size = min(screen.visibleFrame.width * 0.76, screen.visibleFrame.height * 1.2, 1152)
        let rect = desktop ? screen.frame : NSRect(x: 0, y: 0, width: size, height: size * 9 / 16)
        let style: NSWindow.StyleMask = desktop ? .borderless : [.titled, .closable, .miniaturizable, .resizable]
        let w = NSWindow(contentRect: rect, styleMask: style, backing: .buffered, defer: false, screen: screen)
        w.isReleasedWhenClosed = false
        w.delegate = self
        w.isOpaque = false
        w.backgroundColor = .clear
        w.hasShadow = !desktop
        w.ignoresMouseEvents = desktop
        if desktop {
            w.setFrame(screen.frame, display: false)
            w.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) + 1)
            w.collectionBehavior = [.stationary, .canJoinAllSpaces, .ignoresCycle]
            w.hidesOnDeactivate = false
        } else {
            w.title = "Rainlight   •   Akatsuki"
            w.contentAspectRatio = NSSize(width: 16, height: 9)
            w.center()
        }
        let v = Canvas(frame: NSRect(origin: .zero, size: rect.size), device: engine.gpu)
        v.isPaused = true
        v.colorPixelFormat = .bgra8Unorm
        v.clearColor = MTLClearColorMake(0, 0, 0, 0)
        v.layer?.isOpaque = false
        (v.layer as? CAMetalLayer)?.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        v.layer?.backgroundColor = NSColor.clear.cgColor
        v.autoresizingMask = [.width, .height]
        v.delegate = self
        w.contentView = v
        panel = w
        surface = v
        if desktop {
            w.orderFrontRegardless()
        } else {
            w.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
        policy()
        v.draw()
        rebuild()
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if let button = item?.button { button.performClick(nil) }
        return false
    }
    @objc func togglePart(_ item: NSMenuItem) {
        if item.tag == 12 { hiddenParts = 0 } else { hiddenParts ^= 1 << item.tag }
        rebuild()
        if paused { surface?.draw() }
    }
    func policy() {
        options = PlaybackOptions(preferences)
        let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue()
        if let info {
            if let source = IOPSGetProvidingPowerSourceType(info)?.takeUnretainedValue() as String? {
                let unplugged = source == "Battery Power"
                director.power(
                    wasBattery: battery, isBattery: unplugged,
                    enabled: responsive && activeCast && source == "AC Power")
                battery = unplugged
            }
        }
        sampleSystem(power: info)
        let fps = options.fps(
            quiet: reactions.quiet, battery: battery, lowPower: ProcessInfo.processInfo.isLowPowerModeEnabled)
        if surface?.preferredFramesPerSecond != fps { surface?.preferredFramesPerSecond = fps }
        visibility()
    }
    func visibility() {
        let hidden = !(panel?.occlusionState.contains(.visible) ?? false)
        let stopped = paused || sleep || hidden
        if surface?.isPaused != stopped { surface?.isPaused = stopped }
    }
    func windowDidChangeOcclusionState(_ notification: Notification) { visibility() }
    func windowWillClose(_ notification: Notification) { NSApp.terminate(nil) }
    @objc func screenChanged() { if onDesktop { show(desktop: true, mode: mode) } }
    @objc func sleepNow() {
        sleep = true
        visibility()
    }
    @objc func wakeUp() {
        sleep = false
        policy()
        unlocked()
    }
    @objc func unlockNotice(_ note: Notification) { unlocked() }
    func unlocked() {
        let now = CACurrentMediaTime()
        if responsive && activeCast && now - lastUnlock > 2 {
            lastUnlock = now
            director.trigger(7)
        }
    }
    @objc func runStory(_ item: NSMenuItem) {
        if !effects { toggleCast() }
        if mode != .akatsuki { show(desktop: true, mode: .akatsuki) }
        if (100...111).contains(item.tag) { hiddenParts &= ~(1 << (item.tag - 100)) }
        director.trigger(item.tag)
        paused = false
        visibility()
        rebuild()
    }
    @objc func toggleMotion(_ item: NSMenuItem) {
        let key = toggles[item.tag].1
        preferences.set(!preferences.bool(forKey: key), forKey: key)
        rebuild()
        if paused { surface?.draw() }
    }
    @objc func toggleEnvironment(_ choice: NSMenuItem) {
        environment ^= choice.tag
        UserDefaults.standard.set(63 ^ environment, forKey: "disabledEnvironment")
        rebuild()
        if paused { surface?.draw() }
    }
    @objc func toggleCast() {
        effects.toggle()
        UserDefaults.standard.set(!effects, forKey: "muteCast")
        director.play(0)
        director.pendingCharge = false
        director.wake = -10
        rebuild()
    }
    @objc func play(_ sender: NSMenuItem) {
        if !effects { toggleCast() }
        if mode != .akatsuki { show(desktop: true, mode: .akatsuki) }
        director.audition(pair: sender.tag)
        paused = false
        visibility()
        rebuild()
    }
    @objc func preview() { show(desktop: false, mode: .akatsuki) }
    @objc func overlay() { show(desktop: true, mode: .overlay) }
    @objc func akatsuki() { show(desktop: true, mode: .akatsuki) }
    @objc func cityMode() { show(desktop: true, mode: .city) }
    @objc func pause() {
        paused.toggle()
        visibility()
        rebuild()
    }
    @objc func quit() { NSApp.terminate(nil) }
}
