import AppKit

extension Controller {
    static let cinematicEvents: [(Int, String)] = [
        (1, "Itachi · Crows"),
        (2, "Pain · Shinra Tensei"),
        (3, "Tobi · Kamui"),
        (4, "Konan · Paper"),
        (5, "Sharingan Moon"),
        (6, "Charger Wave"),
        (7, "Unlock Eyes"),
        (93, "Itachi · Perfect Susanoo"),
        (30, "Itachi · Armored Susanoo"),
        (31, "Pain · Chibaku Tensei"),
        (32, "Kisame · Shark"),
        (33, "Deidara · Detonation"),
        (34, "Sasori · Puppets"),
        (35, "Orochimaru · Serpent"),
        (36, "Hidan · Ritual"),
        (37, "Itachi · Eclipse Sequence"),
        (80, "Itachi × Tobi"),
        (81, "Nagato × Pain"),
        (83, "Following the Crow"),
    ]

    func rebuild() {
        options = PlaybackOptions(preferences)
        let m = NSMenu()
        func option(_ name: String, _ action: Selector, checked: Bool = false, key: String = "") {
            let o = m.addItem(withTitle: name, action: action, keyEquivalent: key)
            o.target = self
            o.state = checked ? .on : .off
        }
        m.addItem(withTitle: "Rainlight", action: nil, keyEquivalent: "").isEnabled = false
        option("Rainlight Studio…", #selector(openStudio), key: ",")
        option("Akatsuki on Desktop", #selector(akatsuki), checked: onDesktop && mode == .akatsuki)
        option("Preview in Window", #selector(preview), checked: !onDesktop)
        option("Rain Only on Desktop", #selector(overlay), checked: onDesktop && mode == .overlay)
        option("City on Desktop", #selector(cityMode), checked: onDesktop && mode == .city)
        m.addItem(.separator())
        option("Character Effects", #selector(toggleCast), checked: effects)
        let cues = NSMenu()
        for (i, title) in [
            "Itachi & Kisame", "Nagato & Hidan", "Pain & Zetsu", "Tobi & Sasori", "Orochimaru & Deidara",
            "Kakuzu & Konan",
        ].enumerated() {
            let choice = cues.addItem(withTitle: title, action: #selector(play(_:)), keyEquivalent: "")
            choice.target = self
            choice.tag = i
        }
        let action = m.addItem(withTitle: "Play Character Scene", action: nil, keyEquivalent: "")
        action.submenu = cues
        let stories = NSMenu()
        for (id, title) in Self.cinematicEvents {
            let entry = stories.addItem(withTitle: title, action: #selector(runStory(_:)), keyEquivalent: "")
            entry.target = self
            entry.tag = id
        }
        m.addItem(withTitle: "Cinematic Events", action: nil, keyEquivalent: "").submenu = stories
        let parts = NSMenu()
        for (i, title) in characterNames.enumerated() {
            let choice = parts.addItem(withTitle: title, action: #selector(togglePart(_:)), keyEquivalent: "")
            choice.target = self
            choice.tag = i
            choice.state = (hiddenParts & (1 << i)) == 0 ? .on : .off
        }
        let all = parts.addItem(withTitle: "Show All", action: #selector(togglePart(_:)), keyEquivalent: "")
        all.target = self
        all.tag = 12
        m.addItem(withTitle: "Character Layers", action: nil, keyEquivalent: "").submenu = parts
        let motion = NSMenu()
        for (i, flag) in toggles.enumerated() {
            let entry = motion.addItem(withTitle: flag.0, action: #selector(toggleMotion(_:)), keyEquivalent: "")
            entry.target = self
            entry.tag = i
            entry.state = preferences.bool(forKey: flag.1) ? .off : .on
        }
        m.addItem(withTitle: "Motion & Interaction", action: nil, keyEquivalent: "").submenu = motion
        m.addItem(.separator())
        let layers = NSMenu()
        for (i, name) in layerNames.enumerated() {
            let layer = layers.addItem(
                withTitle: name, action: #selector(toggleEnvironment(_:)), keyEquivalent: "")
            layer.target = self
            layer.tag = 1 << i
            layer.state = (environment & layer.tag) != 0 ? .on : .off
        }
        m.addItem(withTitle: "Environment", action: nil, keyEquivalent: "").submenu = layers
        m.addItem(.separator())
        option(paused ? "Resume" : "Pause", #selector(pause), key: "p")
        option("Quit Rainlight", #selector(quit), key: "q")
        item.menu = m
        refreshPanel()
    }
}
