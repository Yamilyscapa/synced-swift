import SwiftUI

struct ChatView: View {
    @State private var viewModel = ChatViewModel()
    @FocusState private var isChatBarFocused: Bool

    var body: some View {
        NavigationStack {
            MessageListView(
                messages: viewModel.messages,
                isSending: viewModel.isSending
            )
            .overlay {
                if viewModel.messages.isEmpty {
                    emptyState
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: viewModel.messages.isEmpty)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemBackground))
            .contentShape(Rectangle())
            .onTapGesture {
                isChatBarFocused = false
            }
            .navigationTitle("Synced")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom) {
                ChatBar(
                    text: $viewModel.input,
                    isSending: viewModel.isSending,
                    onSend: viewModel.send,
                    onSelectAttachment: viewModel.insertAttachment,
                    isFocused: $isChatBarFocused
                )
            }
            .alert(
                "Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                ),
                presenting: viewModel.errorMessage
            ) { _ in
                Button("OK", role: .cancel) {}
            } message: { msg in
                Text(msg)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image("Mascot")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .accessibilityHidden(true)
            Text("Hi, I'm Synced")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color.primary)
            Text("Ask about inventory, suppliers, or restocking.")
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    ChatView()
}
