import ArgumentParser
import Foundation

struct Water: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Inicia um lembrete recorrente de hidratação."
    )

    @Argument(help: "Intervalo em minutos entre os lembretes (padrão: 60)")
    var intervalo: Int?

    func run() throws {
        let minutes = intervalo ?? 60
        let seconds = Double(minutes * 60)

        print("💧 Lembrete de hidratação ativado! Vou avisar-te a cada \(minutes) minutos.")
        print("Pressiona Ctrl+C para parar quando fores para o treino de Handball.")

        while true {
            Thread.sleep(forTimeInterval: seconds)
            SystemService.notificarHidratacao()
            print("🔔 Lembrete enviado às \(formatarHoraAtual())")
        }
    }

    private func formatarHoraAtual() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date())
    }
}
