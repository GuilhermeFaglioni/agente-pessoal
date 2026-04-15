import ArgumentParser
import Foundation

@available(macOS 10.15, *)
struct Resumo: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Panorama completo: Agenda de hoje + Tarefas pendentes."
    )

    func run() async throws {
        let service = EventService()

        print("\n\u{001B}[1m🚀 RESUMO DO DIA — \(formatarDataHoje())\u{001B}[0m")

        print("\n\u{001B}[36m📅 AGENDA DE HOJE\u{001B}[0m")
        print("-------------------")
        let eventos = try await service.buscarEventosHoje()
        if eventos.isEmpty {
            print("  🙌 Nada na agenda! Foco total no código.")
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            for ev in eventos {
                let hora = formatter.string(from: ev.startDate)
                print("  🕒 [\(hora)] \(ev.title ?? "Sem título")")
            }
        }

        print("\n\u{001B}[32m✅ TAREFAS PENDENTES\u{001B}[0m")
        print("-------------------")
        let tarefas = try await service.buscarLembretes()
        if tarefas.isEmpty {
            print("  🎉 Nenhuma tarefa pendente.")
        } else {
            let topTarefas = tarefas.prefix(5)
            for tarefa in topTarefas {
                print("  [ ] \(tarefa.title) \u{001B}[90m(\(tarefa.list))\u{001B}[0m")
            }
            if tarefas.count > 5 {
                print(
                    "  \u{001B}[90m... e mais \(tarefas.count - 5) tarefas. Digite 'agente tarefas' para ver todas.\u{001B}[0m"
                )
            }
        }
        print("")
    }

    private func formatarDataHoje() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.dateFormat = "EEEE, dd 'de' MMMM"
        return formatter.string(from: Date()).capitalized
    }
}
