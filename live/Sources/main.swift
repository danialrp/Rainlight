import AppKit
import Intents
let args = CommandLine.arguments
if args.contains("--focus-status") {
    let status=INFocusStatusCenter.default.authorizationStatus
    print("Focus permission",status.rawValue)
    exit(0)
}
if args.contains("--test-director") { checkDirector(); exit(0) }
do {
    let engine = try Engine()
    let modes: [String:Scene] = ["--demo":.city, "--alpha":.overlay, "--akatsuki":.akatsuki, "--baseline":.akatsuki, "--detail":.akatsuki]
    if args.count >= 5, let mode = modes[args[1]], let w = Int(args[2]), let h = Int(args[3]), let n = Int(args[4]), (1...8192).contains(w), (1...8192).contains(h), n > 0 {
        let start = args.count > 5 ? Float(args[5]) ?? 0 : 0
        // Index 6 is reserved for compatibility with existing preview scripts.
        if args[1]=="--detail" {
            guard args.count==6, let index=Int(args[5]), (0..<12).contains(index), w==h else { throw Failure.arguments }
            try engine.export(w,h,n,mode,start:Float((index/2)*4),detail:index)
        } else {
            let mask=args.count > 7 ? Int(args[7]) ?? -1 : 63
            guard (0...63).contains(mask) else { throw Failure.arguments }
            try engine.export(w,h,n,mode,start:start,effects:args[1] != "--baseline",environment:mask,event:args.count>8 ? Int(args[8]) ?? 0 : 0)
        }
    } else if args.dropFirst().contains(where: { $0.hasPrefix("--") && !["--test-window","--preview","--studio-test","--connect-focus"].contains($0) }) {
        throw Failure.arguments
    } else {
        let app = NSApplication.shared
        let delegate = Controller(engine)
        delegate.test = args.contains("--test-window")
        app.setActivationPolicy(.accessory)
        if args.contains("--studio-test") {delegate.inspectStudio()}
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
} catch { fputs("Error: \(error)\n",stderr); exit(1) }
