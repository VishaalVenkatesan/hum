import Foundation

@main
enum DeckMain {
    static func main() {
        if CommandLine.arguments.dropFirst().first == ClaudeHookCommand.argument {
            exit(ClaudeHookCommand.run())
        }
        LegacyDefaults.migrateIfNeeded()
        DeckApp.main()
    }
}
