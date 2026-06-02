import SwiftUI

struct ScanConfirmOverlay: View {

    let image: UIImage
    let onConfirm: () -> Void
    let onRetake: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .clipped()

            VStack(spacing: 16) {
                Text("Use this receipt?")
                    .font(.headline)

                HStack(spacing: 16) {
                    Button("Retake", action: onRetake)
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("ET.Scanner.RetakeButton")

                    Button("Use Photo", action: onConfirm)
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("ET.Scanner.ConfirmButton")
                }
            }
            .padding()
            .background(.regularMaterial)
        }
    }
}
