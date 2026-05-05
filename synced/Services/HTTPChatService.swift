import Foundation

struct HTTPChatService: ChatService {
    let baseURL: URL
    var session: URLSession = .shared

    func send(_ request: ChatRequest) async throws -> AssistantEnvelope {
        var urlRequest = URLRequest(url: baseURL.appendingPathComponent("chat"))
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await session.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(AssistantEnvelope.self, from: data)
    }
}
