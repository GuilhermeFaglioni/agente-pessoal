import EventKit
import Foundation

struct SimpleTasks: Sendable {
    let id: String
    let title: String
    let list: String
    let priority: Int
    let dueDate: Date?
}

class EventService {
    private let eventStore = EKEventStore()

    private func buscarCalendarioSincronizado() -> EKCalendar? {
        let calendarios = eventStore.calendars(for: .event)

        return calendarios.first { cal in
            (cal.title == "Pessoal") && cal.source.sourceType != .local
        } ?? eventStore.defaultCalendarForNewEvents
    }

    func adicionarLembrete(title: String, priority: Int = 0, dueDate: Date? = nil) async throws {
        let permited = try await eventStore.requestFullAccessToReminders()

        guard permited else {
            print("\(LogIcon.error) Permissão negada para lembretes.")
            return
        }

        let reminder = EKReminder(eventStore: eventStore)
        reminder.title = title
        reminder.priority = priority
        reminder.dueDateComponents = dueDate.map {
            Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: $0)
        }
        reminder.calendar = eventStore.defaultCalendarForNewReminders()

        try eventStore.save(reminder, commit: true)
        print("\(LogIcon.success) Lembrete \(title) criado!")

        let alarm = EKAlarm(relativeOffset: 0)
        reminder.addAlarm(alarm)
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
        event.calendar = buscarCalendarioSincronizado()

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

    func buscarTodosLembretes() async throws -> [SimpleTasks] {
        let permited = try await eventStore.requestFullAccessToReminders()

        guard permited else {
            print("\(LogIcon.error) Permissão negada para Eventos.")
            return []
        }

        let calendar = Calendar.current
        let now = Date()

        let dayBegining = calendar.startOfDay(for: now)

        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: now),
            let dayEnding = calendar.date(bySettingHour: 23, minute: 59, second: 59, of: tomorrow)
        else {
            return []
        }

        let predicate = eventStore.predicateForCompletedReminders(
            withCompletionDateStarting: dayBegining, ending: dayEnding, calendars: nil)

        return await withCheckedContinuation { continuation in
            eventStore.fetchReminders(matching: predicate) { lembretes in
                let lists = lembretes ?? []

                let tasks = lists.map { item in
                    SimpleTasks(
                        id: item.calendarItemIdentifier,
                        title: item.title ?? "Sem título",
                        list: item.calendar.title,
                        priority: item.priority,
                        dueDate: item.dueDateComponents?.date
                    )
                }
                continuation.resume(returning: tasks.sorted { $0.priority < $1.priority })
            }
        }
    }

    func buscarLembretes() async throws -> [SimpleTasks] {
        let permited = try await eventStore.requestFullAccessToEvents()

        guard permited else {
            print("\(LogIcon.error) Permissão negada para Eventos.")
            return []
        }

        let predicate = eventStore.predicateForIncompleteReminders(
            withDueDateStarting: nil,
            ending: nil,
            calendars: nil
        )

        return await withCheckedContinuation { continuation in
            eventStore.fetchReminders(matching: predicate) { lembretes in
                let lists = lembretes ?? []

                let tasks = lists.map { item in
                    SimpleTasks(
                        id: item.calendarItemIdentifier,
                        title: item.title ?? "Sem título",
                        list: item.calendar.title,
                        priority: item.priority,
                        dueDate: item.dueDateComponents?.date
                    )
                }
                continuation.resume(returning: tasks.sorted { $0.priority < $1.priority })
            }
        }
    }

    func doneById(_ id: String) throws {
        guard let item = eventStore.calendarItem(withIdentifier: id) as? EKReminder else {
            throw NSError(
                domain: "EventService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "Item não encontrado"]
            )
        }

        item.isCompleted = true
        item.completionDate = Date()

        try eventStore.save(item, commit: true)
    }
}
