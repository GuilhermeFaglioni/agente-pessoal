import Foundation

enum CLI {
    static func prompt(_ mensagem: String) -> String {
        print("\(mensagem)", terminator: " ")
        return readLine(strippingNewline: true) ?? ""
    }

    static func confirm(_ mensagem: String) -> Bool {
        let resposta = prompt("\(mensagem) (s/n):").lowercased()
        return resposta == "s" || resposta == "sim"
    }
}
