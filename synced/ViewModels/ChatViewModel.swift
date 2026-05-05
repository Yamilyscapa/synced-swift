import Foundation
import Observation

@Observable
@MainActor
final class ChatViewModel {
    var messages: [ChatMessage] = []
    var input: String = ""
    var isSending: Bool = false
    var errorMessage: String?

    let sessionId: String
    private let service: ChatService

    init(service: ChatService? = nil, sessionId: String = UUID().uuidString) {
        self.service = service ?? MockChatService()
        self.sessionId = sessionId
    }

    func insertAttachment(_ item: AttachmentItem) {
        let token = item.token
        if input.isEmpty {
            input = token + " "
        } else if input.hasSuffix(" ") {
            input += token + " "
        } else {
            input += " " + token + " "
        }
    }

    func send() {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSending else { return }

        let userMessage = ChatMessage(role: .user, text: trimmed)
        messages.append(userMessage)
        input = ""
        isSending = true
        errorMessage = nil

        let request = ChatRequest(
            sessionId: sessionId,
            message: trimmed,
            lang: nil,
            responseStyle: nil
        )

        Task {
            do {
                let envelope = try await service.send(request)
                let reply = ChatMessage(
                    role: .assistant,
                    text: envelope.reply,
                    envelope: envelope
                )
                messages.append(reply)
            } catch {
                errorMessage = error.localizedDescription
            }
            isSending = false
        }
    }
}
