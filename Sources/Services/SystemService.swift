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
}
