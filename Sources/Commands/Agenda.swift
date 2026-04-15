import ArgumentParser
import EventKit
import Foundation

struct Agenda: AsyncParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Lista os compromissos de hoje.")

    func run() async throws {
        print("\n📅 \u{001B}[1mSua Agenda de Hoje\u{001B}[0m")
        print("-----------------------------------")

        let service = EventService()
        let events = try await service.buscarEventosHoje()

        if events.isEmpty {
            print("🙌 Nada na agenda! Ótimo dia para focar nos seus projetos pessoais!")
            return
        }

        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"

        for event in events {
            let begining = formatter.string(from: event.startDate)
            let end = formatter.string(from: event.endDate)

            let icon = event.isAllDay ? "☀️" : "🕒"

            print(
                "\(icon) [\(begining) - \(end)] \u{001B}[32m\(event.title ?? "Sem título")\u{001B}[0m"
            )
            if let loc = event.location, !loc.isEmpty {
                print("   📍 \(loc)")
            }
        }
        print("")
    }
}
