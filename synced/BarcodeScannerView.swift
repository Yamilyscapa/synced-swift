//
//  BarcodeScannerView.swift
//  synced
//
//  Created by Yamil Yscapa on 04/05/26.
//

import SwiftUI
import AVFoundation
import Combine

struct BarcodeScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var scanner = BarcodeScannerViewModel()
    
    let onScan: (String) -> Void
    
    var body: some View {
        ZStack {
            // Camera preview
            CameraPreviewView(session: scanner.session)
                .ignoresSafeArea()
            
            // Overlay
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding()
                }
                
                Spacer()
                
                // Scanning frame
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.blue, lineWidth: 3)
                    .frame(width: 280, height: 280)
                    .overlay {
                        VStack {
                            Spacer()
                            Text("Position barcode or QR code")
                                .font(.callout)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                        }
                        .padding(.bottom, 8)
                    }
                
                Spacer()
                
                // Torch toggle
                if scanner.hasTorch {
                    Button {
                        scanner.toggleTorch()
                    } label: {
                        Image(systemName: scanner.isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width: 56, height: 56)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .onAppear {
            scanner.startScanning()
        }
        .onDisappear {
            scanner.stopScanning()
        }
        .onChange(of: scanner.scannedCode) { oldValue, newValue in
            if let code = newValue {
                onScan(code)
                dismiss()
            }
        }
        .alert("Camera Access Required", isPresented: $scanner.showPermissionAlert) {
            Button("Cancel", role: .cancel) {
                dismiss()
            }
            Button("Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("Please allow camera access in Settings to scan barcodes.")
        }
    }
}

// MARK: - Camera Preview

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        context.coordinator.previewLayer = previewLayer
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            context.coordinator.previewLayer?.frame = uiView.bounds
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var previewLayer: AVCaptureVideoPreviewLayer?
    }
}

// MARK: - View Model

class BarcodeScannerViewModel: NSObject, ObservableObject {
    @Published var scannedCode: String?
    @Published var showPermissionAlert = false
    @Published var isTorchOn = false
    @Published var hasTorch = false
    
    let session = AVCaptureSession()
    private var device: AVCaptureDevice?
    
    override init() {
        super.init()
        Task {
            await checkPermission()
        }
    }
    
    private func checkPermission() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            await setupCamera()
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            await MainActor.run {
                if granted {
                    Task {
                        await setupCamera()
                    }
                } else {
                    showPermissionAlert = true
                }
            }
        case .denied, .restricted:
            await MainActor.run {
                showPermissionAlert = true
            }
        @unknown default:
            break
        }
    }
    
    private func setupCamera() async {
        guard let device = AVCaptureDevice.default(for: .video) else { return }
        
        await MainActor.run {
            self.device = device
            self.hasTorch = device.hasTorch
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: device)
            
            if session.canAddInput(input) {
                session.addInput(input)
            }
            
            let output = AVCaptureMetadataOutput()
            
            if session.canAddOutput(output) {
                session.addOutput(output)
                output.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                output.metadataObjectTypes = [
                    .qr,
                    .ean8,
                    .ean13,
                    .code128,
                    .code39,
                    .code93,
                    .upce,
                    .pdf417,
                    .aztec,
                    .dataMatrix
                ]
            }
        } catch {
            print("Camera setup error: \(error)")
        }
    }
    
    func startScanning() {
        guard !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
        }
    }
    
    func stopScanning() {
        guard session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.stopRunning()
        }
        
        if isTorchOn {
            toggleTorch()
        }
    }
    
    func toggleTorch() {
        guard let device = device, device.hasTorch else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = isTorchOn ? .off : .on
            device.unlockForConfiguration()
            isTorchOn.toggle()
        } catch {
            print("Torch error: \(error)")
        }
    }
}

// MARK: - Metadata Delegate

extension BarcodeScannerViewModel: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let metadataObject = metadataObjects.first,
              let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject,
              let code = readableObject.stringValue else { return }
        
        // Haptic feedback
        AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
        
        DispatchQueue.main.async { [weak self] in
            self?.scannedCode = code
        }
    }
}

#Preview("Scanner") {
    Text("Scanner preview not available in simulator")
        .font(.headline)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
}
