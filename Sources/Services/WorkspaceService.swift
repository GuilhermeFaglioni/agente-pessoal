import Foundation

struct WorkspaceService {
    let workSpaces: [String: [String: [String]]] = [
        "study": [
            "Google Chrome": [
                "https://pucminas.instructure.com/?login_success=1",
                "https://gemini.google.com/u/1/app?pageId=none",
            ]
        ]
    ]

    func openWorkSpace(workSpace: String) {
        if let apps = workSpaces[workSpace.lowercased()] {
            for (appName, urls) in apps {
                for url in urls {
                    SystemService.openApp(appName: appName, url: url)
                }
            }
            print("\u{001B}[32mWorkSpace \"\(workSpace)\" aberto com sucesso!\u{001B}[0m")
        } else {
            print("\u{001B}[31mWorkSpace \"\(workSpace)\" não encontrado!\u{001B}[0m")
        }
    }
}
