import Foundation

protocol ChatService {
    func send(_ request: ChatRequest) async throws -> AssistantEnvelope
}
