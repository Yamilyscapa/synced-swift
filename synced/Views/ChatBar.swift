import SwiftUI

struct ChatBar: View {
    @Binding var text: String
    let isSending: Bool
    let onSend: () -> Void
    let onSelectAttachment: ((AttachmentItem) -> Void)?
    var isFocused: FocusState<Bool>.Binding

    @State private var justSent: Bool = false

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
    }

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            attachMenu

            TextField("Responder a Synced…", text: $text, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(1...6)
                .font(.body)
                .focused(isFocused)
                .submitLabel(.send)
                .onSubmit {
                    handleSend()
                    // Immediately re-focus to prevent keyboard from dismissing on first send
                    isFocused.wrappedValue = true
                }
                .onTapGesture {
                    isFocused.wrappedValue = true
                }
                .onChange(of: isSending) { _, newValue in
                    // When sending finishes, keep the keyboard up
                    if newValue == false {
                        isFocused.wrappedValue = true
                    }
                }
                .onChange(of: text) { _, newValue in
                    // After a send, parent likely clears text; keep focus only for that cycle
                    if newValue.isEmpty && justSent {
                        // Re-focus on the next runloop to avoid transient resign
                        DispatchQueue.main.async {
                            isFocused.wrappedValue = true
                        }
                        justSent = false
                    }
                }

            sendButton
        }
        .padding(.horizontal, 10)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.regularMaterial)
                .onTapGesture {
                    // Tapping background focuses the text field
                    isFocused.wrappedValue = true
                }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color(.separator), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var attachMenu: some View {
        Menu {
            Menu {
                ForEach(MockCatalog.providers) { provider in
                    Button {
                        onSelectAttachment?(provider)
                    } label: {
                        Label {
                            VStack(alignment: .leading) {
                                Text(provider.name)
                                if let detail = provider.detail {
                                    Text(detail).font(.caption)
                                }
                            }
                        } icon: {
                            Image(systemName: "shippingbox")
                        }
                    }
                }
            } label: {
                Label("Proveedores", systemImage: "building.2")
            }

            Menu {
                ForEach(MockCatalog.products) { product in
                    Button {
                        onSelectAttachment?(product)
                    } label: {
                        Label {
                            VStack(alignment: .leading) {
                                Text("\(product.id) — \(product.name)")
                                if let detail = product.detail {
                                    Text(detail).font(.caption)
                                }
                            }
                        } icon: {
                            Image(systemName: "cube.box")
                        }
                    }
                }
            } label: {
                Label("Productos", systemImage: "cube.box")
            }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.secondary)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color(.tertiarySystemFill)))
                .contentShape(Circle())
                .frame(minWidth: 44, minHeight: 44)
        }
        .menuStyle(.borderlessButton)
        .menuOrder(.fixed)
        .accessibilityLabel("Agregar adjunto")
    }

    private var sendButton: some View {
        Button(action: handleSend) {
            ZStack {
                Circle()
                    .fill(canSend ? Color.accentColor : Color(.tertiarySystemFill))
                    .frame(width: 32, height: 32)
                if isSending {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                } else {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(canSend ? Color.white : Color.secondary)
                }
            }
            .contentShape(Circle())
            .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
        .animation(.easeInOut(duration: 0.15), value: canSend)
        .animation(.easeInOut(duration: 0.15), value: isSending)
        .accessibilityLabel("Enviar mensaje")
    }

    private func handleSend() {
        guard canSend else { return }
        justSent = true
        onSend()
        // Maintain focus after sending; re-apply on next runloop to avoid dismissal on first send
        DispatchQueue.main.async {
            isFocused.wrappedValue = true
        }
    }
}

#Preview("Empty") {
    @Previewable @FocusState var focused: Bool
    StatefulPreviewWrapper("") { binding in
        ChatBar(text: binding, isSending: false, onSend: {}, onSelectAttachment: { _ in }, isFocused: $focused)
    }
}

#Preview("Filled") {
    @Previewable @FocusState var focused: Bool
    StatefulPreviewWrapper("Check stock for SKU-1234") { binding in
        ChatBar(text: binding, isSending: false, onSend: {}, onSelectAttachment: { _ in }, isFocused: $focused)
    }
}

#Preview("Sending") {
    @Previewable @FocusState var focused: Bool
    StatefulPreviewWrapper("Check stock for SKU-1234") { binding in
        ChatBar(text: binding, isSending: true, onSend: {}, onSelectAttachment: { _ in }, isFocused: $focused)
    }
}

private struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State private var value: Value
    let content: (Binding<Value>) -> Content

    init(_ value: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: value)
        self.content = content
    }

    var body: some View { content($value) }
}
