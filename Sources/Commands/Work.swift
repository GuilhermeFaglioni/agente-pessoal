import ArgumentParser

struct Work: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Iniciar um bloco de trabalho")

    func run() throws {
        print("\(LogIcon.working) Preparando seu Workspace bem rapidão!")
        executar()
    }

    private func executar() {
        SystemService.openApp(appName: "Google Chrome")
        SystemService.openApp(appName: "Antigravity")
        SystemService.openApp(appName: "YouTube Music")
        print("\(LogIcon.success) Tudo pronto! Bom código, Guilherme. \(LogIcon.rocket)")
    }
}
