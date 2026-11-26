import Foundation

@main
enum HumMain {
    static func main() {
        if CommandLine.arguments.dropFirst().first == ClaudeHookCommand.argument {
            exit(ClaudeHookCommand.run())
        }
        HumApp.main()
    }
}
