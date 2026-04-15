import ArgumentParser
import EventKit
import Foundation

struct Tarefas: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Lista todos os lembretes pendentes agrupados por categoria."
    )

    func run() async throws {
        print("\n\u{001B}[1m\(LogIcon.success) Suas Tarefas Pendentes\u{001B}[0m")
        print("-----------------------------------")

        let service = EventService()

        do {
            let tarefas = try await service.buscarLembretes()

            if tarefas.isEmpty {
                print("🙌 Nenhuma tarefa pendente! Ótimo momento para focar nos seus projetos")
            }

            let agrupadas = Dictionary(grouping: tarefas) { $0.list }

            print("\nTarefas pendentes:")

            for lista in agrupadas.keys.sorted() {
                print("\n\u{001B}[34m# \(lista.uppercased())\u{001B}[0m")

                if let itens = agrupadas[lista] {
                    for item in itens {
                        let prioridadeStr = formatarPrioridade(item.priority)
                        let dataStr = formatarData(item.dueDate)

                        print("  [ ] \(prioridadeStr)\(item.title)\(dataStr)")
                    }
                }
            }

            print("\n\u{001B}[1m\(LogIcon.success) Suas Tarefas Concluídas\u{001B}[0m")
            print("-----------------------------------")
            let tarefasConcluidas = try await service.buscarTodosLembretes()

            let agrupadasCompletas = Dictionary(grouping: tarefasConcluidas) { $0.list }

            for lista in agrupadasCompletas.keys.sorted() {
                print("\n\u{001B}[34m# \(lista.uppercased())\u{001B}[0m")

                if let itens = agrupadasCompletas[lista] {
                    for item in itens {
                        let prioridadeStr = formatarPrioridade(item.priority)
                        let dataStr = formatarData(item.dueDate)

                        print("  [x] \(prioridadeStr)\(item.title)\(dataStr)")
                    }
                }
            }
            print("")

        } catch {
            print("\(LogIcon.error) Erro ao carregar tarefas: \(error.localizedDescription)")
        }
    }

    private func formatarPrioridade(_ p: Int) -> String {
        switch p {
        case 1...4: return "\u{001B}[31m(!!!) \u{001B}[0m"
        case 5: return "\u{001B}[33m(!!) \u{001B}[0m"
        case 6...9: return "(!) "
        default: return ""
        }
    }

    private func formatarData(_ data: Date?) -> String {
        guard let data = data else { return "" }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")

        if Calendar.current.isDateInToday(data) {
            formatter.dateFormat = "'hoje às' HH:mm"
        } else {
            formatter.dateFormat = "dd/MM 'às' HH:mm"
        }

        return " \u{001B}[90m— \(formatter.string(from: data))\u{001B}[0m"
    }
}
