import SwiftUI
import SwiftData
import VisionKit

/// Premium feature: live camera barcode scanning backed by `FoodLookupService`.
/// Gated behind the paywall by the caller (`FoodLogView`).
struct BarcodeScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var lookupResult: NutritionInfo?
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            Group {
                if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
                    ScannerRepresentable { barcode in
                        Task { await lookup(barcode: barcode) }
                    }
                    .overlay(alignment: .bottom) {
                        if isLoading {
                            ProgressView("Looking up product…")
                                .padding()
                                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                                .padding()
                        }
                    }
                } else {
                    ContentUnavailableView(
                        "Scanner unavailable",
                        systemImage: "barcode.viewfinder",
                        description: Text("Barcode scanning requires a physical device with a camera.")
                    )
                }
            }
            .navigationTitle("Scan Barcode")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .sheet(item: $lookupResult) { result in
                FoodLookupResultView(result: result) { finalItem in
                    modelContext.insert(FoodEntry(nutrition: finalItem, source: .barcode))
                    dismiss()
                }
            }
            .alert("Lookup failed", isPresented: .constant(errorMessage != nil), actions: {
                Button("OK") { errorMessage = nil }
            }, message: {
                Text(errorMessage ?? "")
            })
        }
    }

    private func lookup(barcode: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            lookupResult = try await FoodLookupService.lookup(barcode: barcode)
        } catch {
            errorMessage = "Couldn't find that product. Try searching manually instead."
        }
    }
}

private struct ScannerRepresentable: UIViewControllerRepresentable {
    let onBarcode: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let controller = DataScannerViewController(
            recognizedDataTypes: [.barcode()],
            qualityLevel: .balanced,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        controller.delegate = context.coordinator
        try? controller.startScanning()
        return controller
    }

    func updateUIViewController(_ uiViewController: DataScannerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onBarcode: onBarcode)
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onBarcode: (String) -> Void
        private var didFire = false

        init(onBarcode: @escaping (String) -> Void) {
            self.onBarcode = onBarcode
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !didFire else { return }
            for item in addedItems {
                if case let .barcode(barcode) = item, let payload = barcode.payloadStringValue {
                    didFire = true
                    onBarcode(payload)
                    break
                }
            }
        }
    }
}
