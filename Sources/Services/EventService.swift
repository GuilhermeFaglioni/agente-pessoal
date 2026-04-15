import EventKit
import Foundation

class EventService {
    private let eventStore = EKEventStore()

    func adicionarLembrete(title: String) async throws {
        let permited = try await eventStore.requestFullAccessToReminders()

        guard permited else {
            print("\(LogIcon.error) Permissão negada para lembretes.")
            return
        }

        let reminder = EKReminder(eventStore: eventStore)
        reminder.title = title
        reminder.calendar = eventStore.defaultCalendarForNewReminders()

        try eventStore.save(reminder, commit: true)
        print("\(LogIcon.success) Lembrete \(title) criado!")
    }

    func adicionarEvento(
        title: String,
        begining: Date,
        end: Date,
        recurrence: EKRecurrenceFrequency? = nil
    ) async throws {
        let permited = try await eventStore.requestFullAccessToEvents()

        guard permited else {
            print("\(LogIcon.error) Permissão negada para Eventos.")
            return
        }

        let event = EKEvent(eventStore: eventStore)

        event.title = title
        event.startDate = begining
        event.endDate = end
        event.calendar = eventStore.defaultCalendarForNewEvents

        if let freq = recurrence {
            let rule = EKRecurrenceRule(
                recurrenceWith: freq,
                interval: 1,
                end: nil
            )
            event.addRecurrenceRule(rule)
        }

        try eventStore.save(event, span: .thisEvent)
        print("📅 Evento sincronizado: \(title)")
    }

    func buscarEventosHoje() async throws -> [EKEvent] {
        let permited = try await eventStore.requestFullAccessToEvents()

        guard permited else {
            print("\(LogIcon.error) Permissão negada para Eventos.")
            return []
        }

        let calendar = Calendar.current
        let now = Date()

        let dayBegining = calendar.startOfDay(for: now)
        let dayEnding = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: now)!

        let predicate = eventStore.predicateForEvents(
            withStart: dayBegining, end: dayEnding, calendars: nil)

        let events = eventStore.events(matching: predicate)

        return events.sorted { $0.startDate < $1.startDate }
    }
}
