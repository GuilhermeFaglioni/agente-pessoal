import ArgumentParser
import EventKit
import Foundation

struct Add: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Adicionar uma tarefa")

    func run() async throws {
        print("Agente de Organização: Novo Item \(LogIcon.calendar)")
        print("-----------------------------------")

        let name = CLI.prompt("Nome: ")
        guard !name.isEmpty else {
            print("❌ O nome não pode ser vazio.")
            return
        }
        let isEvent = CLI.confirm("É um evento no calendário ?")

        let service = EventService()

        if isEvent {
            let day = CLI.prompt("\(LogIcon.calendar) Dia (DD/MM/AAAA ou 'hoje')")
            let begining = CLI.prompt("\(LogIcon.calendar) Horário de início: (HH:mm)")
            let end = CLI.prompt(
                "\(LogIcon.calendar) Horário de término: (HH:mm) - enter para sem fim definido")
            let rec = CLI.prompt("Recorrência: (diaria, semanal, mensal  ou enter para nenhuma)")

            let initDate = converterParaData(day: day, time: begining)
            let endDate =
                end.isEmpty
                ? initDate.addingTimeInterval(3600) : converterParaData(day: day, time: end)
            let frequency = mapearRecorrencia(rec)

            try await service.adicionarEvento(
                title: name, begining: initDate, end: endDate, recurrence: frequency)
        } else {
            let priorityInput = CLI.prompt(
                "Prioridade (1-Alta, 5-Média, 9-Baixa ou enter para nenhuma): ")
            let priority = Int(priorityInput) ?? 0

            let dateInput = CLI.prompt("Data de entrega (DD/MM/AAAA HH:mm ou enter para nenhuma): ")
            var finalDueDate: Date? = nil

            if !dateInput.isEmpty {
                let formatter = DateFormatter()
                formatter.dateFormat = "dd/MM/yyyy HH:mm"
                finalDueDate = formatter.date(from: dateInput)

                if finalDueDate == nil {
                    print(
                        "\(LogIcon.error) Formato de data inválido. O lembrete será criado sem data."
                    )
                }
            }

            try await service.adicionarLembrete(
                title: name,
                priority: priority,
                dueDate: finalDueDate
            )
        }
    }

    private func converterParaData(day: String, time: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy HH:mm"
        formatter.locale = Locale(identifier: "pt_BR")  // Garante o padrão brasileiro

        let finalDay =
            day.lowercased() == "hoje"
            ? String(formatter.string(from: Date()).prefix(10))  // Convertendo Substring para String
            : day

        if let data = formatter.date(from: "\(finalDay) \(time)") {
            return data
        }
        return Date()
    }

    private func mapearRecorrencia(_ text: String) -> EKRecurrenceFrequency? {
        switch text.lowercased() {
        case "diaria", "diariamente": return .daily
        case "semanal", "semanalmente": return .weekly
        case "mensal", "mensalmente": return .monthly
        default: return nil
        }
    }
}
