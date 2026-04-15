import Foundation

struct SystemService {
    static func openApp(appName: String, url: String? = nil) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")

        var args = ["-a", appName]

        if let url = url {
            args.append(url)
        }

        process.arguments = args

        do {
            try process.run()
        } catch {
            print("❌ Erro ao abrir \(appName): \(error)")
        }
    }

    static func notificarHidratacao() {
        let mensagem = "Vai beber água porra!"

        let say = Process()
        say.executableURL = URL(fileURLWithPath: "/usr/bin/say")
        say.arguments = ["-v", "Luciana", mensagem]

        let script = Process()
        script.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
        script.arguments = [
            "-e",
            "display notification \"Hora de beber água! 💧\" with title \"Agente de Organização\"",
        ]

        try? say.run()
        try? script.run()
    }
}
