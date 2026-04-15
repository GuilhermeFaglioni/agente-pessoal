import ArgumentParser

@available(macOS 10.15, *)
@main  // <-- Isso substitui a necessidade do arquivo main.swift
struct Agente: AsyncParsableCommand {

    static let configuration = CommandConfiguration(
        abstract: "Meu Agente de Organização Pessoal",
        subcommands: [Work.self, Add.self, Agenda.self]
    )
}
