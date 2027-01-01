import AppKit
import IOKit.ps
import Intents

struct Anniversary {
    var solar = false, month = 1, day = 1
    init(_ solar: Bool = false, _ month: Int = 1, _ day: Int = 1) {
        self.solar = solar
        self.month = month
        self.day = day
    }
    init(_ db: UserDefaults) {
        let persian = db.bool(forKey: "persianDate")
        self.init(
            persian, db.object(forKey: "birthM") as? Int ?? 1,
            db.object(forKey: "birthD") as? Int ?? 1)
    }
    var maxDay: Int {
        if !(1...12).contains(month) { return 0 }
        if solar { return month <= 6 ? 31 : 30 }
        return [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1]
    }
    func save(_ db: UserDefaults) {
        guard day >= 1 && day <= maxDay else { return }
        db.set(solar, forKey: "persianDate")
        db.set(month, forKey: "birthM")
        db.set(day, forKey: "birthD")
    }
    func matches(_ date: Date) -> Bool {
        let cal = Calendar(identifier: solar ? .persian : .gregorian)
        return cal.component(.month, from: date) == month && cal.component(.day, from: date) == day
    }
}

final class Responses {
    var lastLevel: Int?
    var below = false, away = false, quiet = false
    var slowdown: Float = 0, low: Float = 0, minutes = 0
    var lastCode: Double = -99, lastReturn: Double = -99
    var pending = [Int]()
    func add(_ id: Int) {
        if !pending.contains(id) && pending.count < 8 { pending.append(id) }
    }
    func power(_ level: Int, plugged: Bool) {
        if let last = lastLevel, last < 100 && level >= 100 && plugged { add(86) }
        lastLevel = level
        below = level < 20
    }
    func input(idle: Double) {
        if idle >= 300 && !away {
            add(87)
            away = true
        }
        if idle < 5 && away {
            away = false
            pending.removeAll { $0 == 87 }
        }
    }
    func activity(bundle: String, name: String, now: Double, opened: Bool) {
        let coding =
            ["com.microsoft.VSCode", "com.microsoft.VSCodeInsiders", "com.openai.codex", "com.openai.Codex"]
            .contains(bundle) || ["Codex", "Visual Studio Code", "Visual Studio Code - Insiders"].contains(name)
        if coding && now - lastCode > 8 {
            add(84)
            lastCode = now
        }
        if !opened && bundle == "com.apple.finder" && now - lastReturn > 7 {
            add(85)
            lastReturn = now
        }
    }
    func calendar(_ date: Date, db: UserDefaults?, special: Bool = true) {
        let parts = Calendar(identifier: .gregorian).dateComponents(
            [.hour, .minute, .year, .month, .day], from: date)
        guard let hour = parts.hour, let minute = parts.minute, let year = parts.year, let month = parts.month,
            let day = parts.day
        else { return }
        minutes = hour * 60 + minute
        let key = year * 10000 + month * 100 + day
        guard let db = db, special else { return }
        if !db.bool(forKey: "skipBirthday") && Anniversary(db).matches(date)
            && db.integer(forKey: "celebrated") != key
        {
            add(89)
            db.set(key, forKey: "celebrated")
        }
    }
    func approach(_ dt: Float) {
        let k = 1 - exp(-dt * 1.36)
        slowdown += ((quiet ? 1 : 0) - slowdown) * k
        low += ((below ? 1 : 0) - low) * k
    }
    func flush(_ d: Director) {
        guard d.canQueue && !pending.isEmpty else { return }
        d.trigger(pending.removeFirst())
    }
}

extension Controller {
    var systemCues: Bool { !preferences.bool(forKey: "disableReactions") }
    var focusSource: String {
        if preferences.bool(forKey: "quietManual") { return "Manual" }
        if INFocusStatusCenter.default.authorizationStatus == .authorized {
            if let v = INFocusStatusCenter.default.focusStatus.isFocused { return v ? "Active" : "Off" }
            return "Unavailable"
        }
        switch INFocusStatusCenter.default.authorizationStatus {
        case .restricted: return "Restricted"
        case .denied: return "Access denied"
        default: return "Permission needed"
        }
    }
    @objc func authorizeFocus() {
        guard INFocusStatusCenter.default.authorizationStatus == .notDetermined else {
            refreshPanel()
            return
        }
        INFocusStatusCenter.default.requestAuthorization { [weak self] _ in
            DispatchQueue.main.async {
                self?.policy()
                self?.refreshPanel()
            }
        }
    }
    @objc func activated(_ note: Notification) {
        guard !test, systemCues, activeCast, !sleep, !paused,
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        else { return }
        reactions.activity(
            bundle: app.bundleIdentifier ?? "", name: app.localizedName ?? "", now: CACurrentMediaTime(),
            opened: note.name == NSWorkspace.didLaunchApplicationNotification)
    }
    func sampleSystem(power snapshot: CFTypeRef?) {
        let enabled = systemCues && !test && !sleep && !paused && activeCast
        reactions.calendar(Date(), db: enabled ? preferences : nil)
        reactions.quiet =
            preferences.bool(forKey: "quietManual")
            || (systemCues && !test && INFocusStatusCenter.default.authorizationStatus == .authorized
                && INFocusStatusCenter.default.focusStatus.isFocused == true)
        if !enabled {
            if !systemCues {
                reactions.pending.removeAll()
                reactions.below = false
            }
            return
        }
        if let snapshot,
            let sources = IOPSCopyPowerSourcesList(snapshot)?.takeRetainedValue() as? [CFTypeRef]
        {
            for src in sources {
                guard
                    let data = IOPSGetPowerSourceDescription(snapshot, src)?.takeUnretainedValue()
                        as? [String: Any],
                    data[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                    let now = data[kIOPSCurrentCapacityKey] as? Int,
                    let maxPower = data[kIOPSMaxCapacityKey] as? Int,
                    maxPower > 0
                else { continue }
                reactions.power(min(100, 100 * now / maxPower), plugged: !battery)
                break
            }
        }
        let types: [CGEventType] = [
            .keyDown, .mouseMoved, .leftMouseDown, .rightMouseDown, .scrollWheel, .flagsChanged,
            .leftMouseDragged,
        ]
        var idle = Double.infinity
        for type in types {
            idle = min(idle, CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: type))
            if idle < 5 { break }  // all smaller values take the same branch in input(idle:)
        }
        reactions.input(idle: idle)
    }
}
