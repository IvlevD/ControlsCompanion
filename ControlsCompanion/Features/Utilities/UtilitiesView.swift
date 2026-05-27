import SwiftUI

struct UtilitiesView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink(destination: MAToolView()) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.cyan.opacity(0.15))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "arrow.left.arrow.right")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(.cyan)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("mA Tool")
                                    .font(.headline)
                                Text("Loop converter & signal calculator")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Utilities")
        }
    }
}
