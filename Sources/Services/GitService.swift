import Foundation

struct GitService {
    static func abrirPRs(repo: String) {
        let repos: [String: String] = [
            "bip-frontend": "https://github.com/GuilhermeFaglioni/BipFrontend/pulls",
            "bip-backend": "https://github.com/GuilhermeFaglioni/BipBackend/pulls",
        ]

        if let url = repos[repo.lowercased()] {
            SystemService.openApp(appName: "Google Chrome", url: url)
            print("📦 Abrindo Pull Requests de \(repo.uppercased())...")
        } else {
            print("❌ Repositório não encontrado: \(repo)")
        }
    }
}
