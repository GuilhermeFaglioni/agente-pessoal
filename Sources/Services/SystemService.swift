import Foundation

struct SystemService {
    static func openApp(appName: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/open")

        process.arguments = ["-a", appName]

        do {
            try process.run()
        } catch {
            print("❌ Erro ao abrir \(appName): \(error)")
        }
    }
}
