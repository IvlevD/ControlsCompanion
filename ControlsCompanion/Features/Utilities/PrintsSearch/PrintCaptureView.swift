import SwiftUI
import PhotosUI
import CoreData

struct PrintCaptureView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var context

    @State private var showingCamera = false
    @State private var pickerItem: PhotosPickerItem?
    @State private var isProcessing = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Button {
                    showingCamera = true
                } label: {
                    Label("Take Photo", systemImage: "camera.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.indigo)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    Label("Choose from Library", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Spacer()
            }
            .padding(20)
            .navigationTitle("New Print")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .overlay {
                if isProcessing {
                    ProgressView("Scanning text…")
                        .padding(20)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .disabled(isProcessing)
            .fullScreenCover(isPresented: $showingCamera) {
                PrintCameraView(
                    onCapture: { image in
                        showingCamera = false
                        Task { await process(image) }
                    },
                    onCancel: { showingCamera = false }
                )
                .ignoresSafeArea()
            }
            .onChange(of: pickerItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        await process(image)
                    }
                    pickerItem = nil
                }
            }
        }
    }

    private func process(_ image: UIImage) async {
        isProcessing = true
        defer { isProcessing = false }

        let ocrResults = await PrintOCRService.recognizeText(in: image)

        let printID = UUID().uuidString
        let savedPrint = SavedPrint(context: context)
        savedPrint.id = printID
        savedPrint.title = "Print — \(Date().formatted(date: .abbreviated, time: .omitted))"
        savedPrint.createdAt = Date()
        savedPrint.updatedAt = Date()
        savedPrint.ocrResultsData = try? JSONEncoder().encode(ocrResults)
        savedPrint.strokesData = try? JSONEncoder().encode([MarkupStroke]())
        savedPrint.thumbnailData = Self.thumbnail(for: image)?.jpegData(compressionQuality: 0.7)

        PrintImageStorage.save(image, printID: printID)
        try? context.save()

        dismiss()
    }

    private static func thumbnail(for image: UIImage, maxDimension: CGFloat = 300) -> UIImage? {
        let scale = min(maxDimension / image.size.width, maxDimension / image.size.height, 1)
        guard scale < 1 else { return image }
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }
}
