import AppKit

enum TerminalJumper {
    private static let bundleIDs: [String: String] = [
        "iTerm.app": "com.googlecode.iterm2",
        "Apple_Terminal": "com.apple.Terminal",
        "vscode": "com.microsoft.VSCode",
        "WarpTerminal": "dev.warp.Warp-Stable",
        "ghostty": "com.mitchellh.ghostty",
        "zed": "dev.zed.Zed"
    ]

    @discardableResult
    static func jump(to terminal: ClaudeTerminal) -> Bool {
        if let id = terminal.itermSessionID, focusITerm(sessionID: id) {
            return true
        }
        guard
            let program = terminal.program,
            let bundleID = bundleIDs[program],
            let app = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first
        else { return false }
        return app.activate()
    }

    private static func focusITerm(sessionID: String) -> Bool {
        guard sessionID.allSatisfy({ $0.isHexDigit || $0 == "-" }) else { return false }
        let source = """
        tell application id "com.googlecode.iterm2"
            repeat with aWindow in windows
                repeat with aTab in tabs of aWindow
                    repeat with aSession in sessions of aTab
                        if unique id of aSession is "\(sessionID)" then
                            select aWindow
                            tell aTab to select
                            tell aSession to select
                            activate
                            return true
                        end if
                    end repeat
                end repeat
            end repeat
        end tell
        return false
        """
        var error: NSDictionary?
        let result = NSAppleScript(source: source)?.executeAndReturnError(&error)
        return error == nil && result?.booleanValue == true
    }
}
