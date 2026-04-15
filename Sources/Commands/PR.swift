import ArgumentParser
import Foundation

struct PR: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Abre os PR's")

    @Argument(help: "Digite o nome do repo: (Ex: bip-frontend)")
    var repo: String

    func run() throws {
        GitService.abrirPRs(repo: repo)
    }
}
