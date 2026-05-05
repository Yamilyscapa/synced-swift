import Foundation

enum ChatLang: String, Codable {
    case en
    case es
}

enum ChatResponseStyle: String, Codable {
    case conversational
    case analytical
    case dataHeavy = "data_heavy"
}

struct ChatRequest: Codable {
    let sessionId: String
    let message: String
    var lang: ChatLang?
    var responseStyle: ChatResponseStyle?

    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case message
        case lang
        case responseStyle = "response_style"
    }
}
