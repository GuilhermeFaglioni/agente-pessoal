import ArgumentParser
import Foundation

struct Done: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Marcar um lembrete como feito")

    func run() async throws {
        let service = EventService()
        let tasks = try await service.buscarLembretes()

        if tasks.isEmpty {
            print("🙌 Nada para concluir!")
            return
        }

        for (index, tarefa) in tasks.enumerated() {
            print(
                "  \u{001B}[32m\(index + 1).\u{001B}[0m \(tarefa.title) \u{001B}[90m(\(tarefa.list))\u{001B}[0m"
            )
        }

        print("\nNúmero da tarefa: ", terminator: "")

        if let input = readLine(), let escolha = Int(input), escolha > 0 && escolha <= tasks.count {
            let tarefaSelecionada = tasks[escolha - 1]

            try service.doneById(tarefaSelecionada.id)

            print("\n✅ '\(tarefaSelecionada.title)' concluída!")
        } else {
            print("\nOperação cancelada ou entrada inválida.")
        }
    }
}
