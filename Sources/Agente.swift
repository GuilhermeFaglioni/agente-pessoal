import ArgumentParser

@available(macOS 10.15, *)
@main
struct Agente: AsyncParsableCommand {

    static let configuration = CommandConfiguration(
        abstract: "Meu Agente de Organização Pessoal",
        subcommands: [
            Work.self, Add.self, Agenda.self, PR.self, Tarefas.self, Resumo.self, Workspace.self,
            Water.self, Done.self,
        ]
    )
}
