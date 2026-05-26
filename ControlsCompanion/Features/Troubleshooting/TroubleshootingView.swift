import SwiftUI

struct TroubleshootingView: View {
    @State private var issues = DataLoader.loadTroubleshooting()
    @State private var searchText = ""

    private var deviceTypes: [String] {
        var seen = Set<String>()
        return issues.compactMap { seen.insert($0.deviceType).inserted ? $0.deviceType : nil }
    }

    private var isSearching: Bool { !searchText.isEmpty }

    private var filteredIssues: [TroubleshootingIssue] {
        let q = searchText.lowercased()
        return issues.filter {
            $0.issue.lowercased().contains(q) ||
            $0.deviceType.lowercased().contains(q) ||
            $0.symptoms.contains { $0.lowercased().contains(q) } ||
            $0.likelyCauses.contains { $0.lowercased().contains(q) }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isSearching {
                    flatList(filteredIssues)
                } else {
                    categorizedList
                }
            }
            .navigationTitle("Troubleshooting")
            .searchable(text: $searchText, prompt: "Search issues, symptoms, devices…")
            .navigationDestination(for: TroubleshootingIssue.self) { issue in
                IssueDetailView(issue: issue)
            }
        }
    }

    private var categorizedList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: .sectionHeaders) {
                ForEach(deviceTypes, id: \.self) { deviceType in
                    let typeIssues = issues.filter { $0.deviceType == deviceType }
                    let style = troubleshootDeviceStyle(deviceType)
                    Section {
                        VStack(spacing: 10) {
                            ForEach(typeIssues) { issue in
                                NavigationLink(value: issue) {
                                    IssueCard(issue: issue)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 20)
                    } header: {
                        HStack(spacing: 7) {
                            Image(systemName: style.icon)
                                .font(.caption.bold())
                                .foregroundStyle(style.color)
                            Text(deviceType.uppercased())
                                .font(.caption.bold())
                                .foregroundStyle(style.color)
                                .kerning(0.5)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.top, 8)
        }
    }

    private func flatList(_ items: [TroubleshootingIssue]) -> some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(items) { issue in
                            NavigationLink(value: issue) {
                                IssueCard(issue: issue)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
        }
    }
}

// MARK: - Issue Card

private struct IssueCard: View {
    let issue: TroubleshootingIssue
    @Environment(\.colorScheme) private var colorScheme

    private var style: (icon: String, color: Color) { troubleshootDeviceStyle(issue.deviceType) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(style.color.opacity(0.14))
                    .frame(width: 50, height: 50)
                Image(systemName: style.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(style.color)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(issue.issue)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)

                Text(issue.symptoms.first ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Label("\(issue.steps.count) steps", systemImage: "list.number")
                    .font(.caption2.bold())
                    .foregroundStyle(style.color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(style.color.opacity(0.12))
                    .clipShape(Capsule())
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.05), radius: 6, x: 0, y: 2)
    }
}
