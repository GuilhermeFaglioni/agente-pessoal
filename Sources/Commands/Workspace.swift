import ArgumentParser
import Foundation

struct Workspace: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Abre os workSpaces")

    @Argument(help: "Digite o nome do workSpace: (Ex: study)")
    var workSpace: String

    func run() throws {
        WorkspaceService().openWorkSpace(workSpace: workSpace)
    }
}
