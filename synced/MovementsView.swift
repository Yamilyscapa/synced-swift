//
//  MovementsView.swift
//  synced
//
//  Created by Yamil Yscapa on 04/05/26.
//

import SwiftUI

enum MovementType: String, CaseIterable {
    case all = "All"
    case inbound = "In"
    case outbound = "Out"
    case sales = "Sales"
    case returns = "Returns"
    
    var icon: String {
        switch self {
        case .all: return "arrow.left.arrow.right"
        case .inbound: return "arrow.down.circle.fill"
        case .outbound: return "arrow.up.circle.fill"
        case .sales: return "cart.fill"
        case .returns: return "arrow.uturn.backward.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .all: return .blue
        case .inbound: return .green
        case .outbound: return .orange
        case .sales: return .purple
        case .returns: return .red
        }
    }
}

struct MovementsView: View {
    @State private var selectedType: MovementType = .all
    @State private var searchText = ""
    @State private var showingAddMovement = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    // Filter picker
                    Picker("Movement Type", selection: $selectedType) {
                        ForEach(MovementType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    
                    // Movements list
                    List {
                        ForEach(0..<20) { index in
                            MovementRowView(
                                id: "MOV-\(String(format: "%05d", index))",
                                type: MovementType.allCases.filter { $0 != .all }.randomElement() ?? .inbound,
                                product: "Product \(index % 10)",
                                quantity: Int.random(in: 1...50),
                                date: Date().addingTimeInterval(-Double.random(in: 0...604800))
                            )
                        }
                    }
                    .listStyle(.plain)
                }
                
                // Floating Add Button
                Button {
                    showingAddMovement = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(.blue)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                }
                .padding()
            }
            .navigationTitle("Movements")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search movements...")
            .sheet(isPresented: $showingAddMovement) {
                AddMovementView()
            }
        }
    }
}

struct MovementRowView: View {
    let id: String
    let type: MovementType
    let product: String
    let quantity: Int
    let date: Date
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .font(.title3)
                .foregroundStyle(type.color)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(product)
                    .font(.headline)
                
                HStack(spacing: 4) {
                    Text(id)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text("•")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Text("\(quantity > 0 ? "+" : "")\(quantity)")
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(quantity > 0 ? .green : .red)
        }
        .padding(.vertical, 4)
    }
}

struct AddMovementView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var movementType: MovementType = .inbound
    @State private var product: String = ""
    @State private var quantity: String = ""
    @State private var notes: String = ""
    @State private var date: Date = Date()
    @State private var showingScanner = false
    
    private var isValid: Bool {
        !product.isEmpty && !quantity.isEmpty && Int(quantity) != nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Movement Details") {
                    Picker("Type", selection: $movementType) {
                        ForEach(MovementType.allCases.filter { $0 != .all }, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    
                    HStack {
                        TextField("Product or SKU", text: $product)
                            .autocorrectionDisabled()
                        
                        Button {
                            showingScanner = true
                        } label: {
                            Image(systemName: "barcode.viewfinder")
                                .font(.title3)
                                .foregroundStyle(.blue)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    HStack {
                        TextField("Quantity", text: $quantity)
                            .keyboardType(.numberPad)
                        
                        Text("units")
                            .foregroundStyle(.secondary)
                    }
                    
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
                
                Section("Additional Information") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Register Movement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        // TODO: Save movement
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
            .fullScreenCover(isPresented: $showingScanner) {
                BarcodeScannerView { code in
                    product = code
                }
            }
        }
    }
}

#Preview {
    MovementsView()
}
#Preview("Add Movement") {
    AddMovementView()
}

