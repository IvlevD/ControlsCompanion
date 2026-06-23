import SwiftUI

// MARK: - Tab Definition

enum AppTab: CaseIterable, Hashable {
    case troubleshoot, procedures, testEquipment, utilities, team
    case favorites, jobNotes, glossary, settings

    var tabLabel: String {
        switch self {
        case .troubleshoot:  return "Troubleshoot"
        case .procedures:    return "Procedures"
        case .testEquipment: return "Tools"
        case .utilities:     return "Utilities"
        case .team:          return "Team"
        case .favorites:     return "Favorites"
        case .jobNotes:      return "Job Notes"
        case .glossary:      return "Glossary"
        case .settings:      return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .troubleshoot:  return "stethoscope"
        case .procedures:    return "checklist"
        case .testEquipment: return "wrench.and.screwdriver"
        case .utilities:     return "slider.horizontal.3"
        case .team:          return "person.3.fill"
        case .favorites:     return "star"
        case .jobNotes:      return "list.bullet.clipboard.fill"
        case .glossary:      return "book.closed"
        case .settings:      return "gearshape"
        }
    }
}

// MARK: - Root View

struct RootTabView: View {

    @Environment(CloudKitManager.self) private var ck
    @Environment(EntitlementManager.self) private var entitlements
    @State private var selectedTab: AppTab = .troubleshoot
    @State private var showingMore = false
    @State private var showingPaywall = false
    @State private var utilityRoute: UtilityRoute? = nil
    private let quickActions = QuickActionManager.shared

    private let page1: [AppTab] = [.troubleshoot, .procedures, .testEquipment, .utilities, .team]
    private let page2: [AppTab] = [.favorites, .jobNotes, .glossary, .settings]
    private let barHeight: CGFloat = 49
    private let proTabs: Set<AppTab> = [.utilities, .team, .favorites, .jobNotes]

    var body: some View {
        GeometryReader { geo in
            let safeBottom  = geo.safeAreaInsets.bottom
            let totalBottom = barHeight + safeBottom

            ZStack(alignment: .bottom) {

                // ── Content (all views always alive, state preserved) ──
                contentStack
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, totalBottom)

                // ── Custom Tab Bar ────────────────────────────────────
                VStack(spacing: 0) {
                    Divider()

                    // Clip window: fixed to screen width, leading-anchored
                    Color.clear
                        .frame(width: geo.size.width, height: barHeight)
                        .overlay(alignment: .leading) {
                            HStack(spacing: 0) {
                                tabPage(tabs: page1,
                                        toggleLabel: "More",
                                        toggleIcon:  "ellipsis.circle",
                                        pageWidth:   geo.size.width,
                                        itemCount:   6)

                                tabPage(tabs: page2,
                                        toggleLabel: "Back",
                                        toggleIcon:  "chevron.backward.circle",
                                        pageWidth:   geo.size.width,
                                        itemCount:   5)
                            }
                            .offset(x: showingMore ? -geo.size.width : 0)
                            .animation(.easeInOut(duration: 0.3), value: showingMore)
                        }
                        .clipped()

                    // Fill home indicator area with background
                    Color(UIColor.systemBackground)
                        .frame(width: geo.size.width, height: safeBottom)
                }
                .frame(width: geo.size.width)
                .background(Color(UIColor.systemBackground))
                .ignoresSafeArea(edges: .bottom)
            }
            .ignoresSafeArea(edges: .bottom)
            .sheet(isPresented: $showingPaywall) {
                PaywallView().environment(entitlements)
            }
            .task {
                if let action = quickActions.pendingAction {
                    applyQuickAction(action)
                    quickActions.pendingAction = nil
                }
            }
            .onChange(of: quickActions.pendingAction) { _, action in
                guard let action else { return }
                applyQuickAction(action)
                quickActions.pendingAction = nil
            }
            .onChange(of: quickActions.pendingToolID) { _, id in
                guard id != nil else { return }
                if showingMore { showingMore = false }
                selectedTab = .testEquipment
            }
            .onChange(of: selectedTab) { _, tab in
                if tab == .team {
                    ck.markTeamViewed()
                    if !ck.teamCode.isEmpty {
                        Task { await ck.loadTeamData(code: ck.teamCode) }
                    }
                }
            }
        }
    }

    private func applyQuickAction(_ action: QuickAction) {
        guard entitlements.hasAccess else {
            showingPaywall = true
            return
        }
        switch action {
        case .maTool:
            selectedTab = .utilities
            utilityRoute = .maTool
        case .thermocoupleChart:
            selectedTab = .utilities
            utilityRoute = .thermocoupleChart
        case .printsSearch:
            selectedTab = .utilities
            utilityRoute = .printsSearch
        case .newJobNote:
            if showingMore { showingMore = false }
            selectedTab = .jobNotes
        }
    }

    // MARK: - Tab Page Builder

    @ViewBuilder
    private func tabPage(tabs: [AppTab], toggleLabel: String,
                         toggleIcon: String, pageWidth: CGFloat,
                         itemCount: Int = 5) -> some View {
        let itemWidth = pageWidth / CGFloat(itemCount)

        HStack(spacing: 0) {
            ForEach(tabs, id: \.self) { tab in
                Button {
                    if proTabs.contains(tab) && !entitlements.hasAccess {
                        showingPaywall = true
                    } else {
                        selectedTab = tab
                    }
                } label: {
                    tabItemView(tab)
                        .frame(width: itemWidth, height: barHeight)
                }
                .buttonStyle(.plain)
            }

            // More / Back toggle button
            Button {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showingMore.toggle()
                }
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: toggleIcon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                    Text(toggleLabel)
                        .font(.system(size: 10))
                }
                .foregroundStyle(.gray)
                .frame(width: itemWidth, height: barHeight)
            }
            .buttonStyle(.plain)
        }
        .frame(width: pageWidth)
    }

    @ViewBuilder
    private func tabItemView(_ tab: AppTab) -> some View {
        let isSelected = selectedTab == tab
        let badgeCount = tab == .team ? ck.newActivityCount : 0
        let isLocked = proTabs.contains(tab) && !entitlements.hasAccess
        let label = VStack(spacing: 3) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: tab.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .opacity(isLocked ? 0.5 : 1)
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(3)
                        .background(Color.gray)
                        .clipShape(Circle())
                        .offset(x: 10, y: -6)
                } else if badgeCount > 0 {
                    Text(badgeCount > 99 ? "99+" : "\(badgeCount)")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 3)
                        .padding(.vertical, 2)
                        .background(.red)
                        .clipShape(Capsule())
                        .offset(x: 10, y: -6)
                }
            }
            Text(tab.tabLabel)
                .font(.system(size: 10))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(isSelected ? Color.cyan : Color.gray)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)

        if isSelected {
            if #available(iOS 26, *) {
                label.glassEffect(in: Capsule())
            } else {
                label.background(Capsule().fill(.ultraThinMaterial))
            }
        } else {
            label
        }
    }

    // MARK: - Content Stack

    @ViewBuilder
    private var contentStack: some View {
        ZStack {
            TroubleshootingView()
                .opacity(selectedTab == .troubleshoot  ? 1 : 0)
                .allowsHitTesting(selectedTab == .troubleshoot)

            ProceduresView()
                .opacity(selectedTab == .procedures    ? 1 : 0)
                .allowsHitTesting(selectedTab == .procedures)

            ToolsView()
                .opacity(selectedTab == .testEquipment ? 1 : 0)
                .allowsHitTesting(selectedTab == .testEquipment)

            UtilitiesView(route: $utilityRoute)
                .opacity(selectedTab == .utilities     ? 1 : 0)
                .allowsHitTesting(selectedTab == .utilities)

            TeamView()
                .opacity(selectedTab == .team          ? 1 : 0)
                .allowsHitTesting(selectedTab == .team)

            FavoritesView()
                .opacity(selectedTab == .favorites     ? 1 : 0)
                .allowsHitTesting(selectedTab == .favorites)

            DeviceHistoryView()
                .opacity(selectedTab == .jobNotes      ? 1 : 0)
                .allowsHitTesting(selectedTab == .jobNotes)

            GlossaryView()
                .opacity(selectedTab == .glossary      ? 1 : 0)
                .allowsHitTesting(selectedTab == .glossary)

            SettingsView()
                .opacity(selectedTab == .settings      ? 1 : 0)
                .allowsHitTesting(selectedTab == .settings)
        }
    }
}
