import SwiftUI

enum PageType: String, CaseIterable, Identifiable {
    case individual = "选择项目翻译"
    case directory = "选择目录翻译"
    case specific = "提取合成"
    case settings = "设置"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .individual: return "folder.fill"
        case .directory: return "folder"
        case .specific: return "doc.text.magnifyingglass"
        case .settings: return "gearshape"
        }
    }
}

struct MainView: View {
    @State private var selectedPage: PageType = .individual
    
    var body: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("I18nWriter")
                            .font(.system(size: 16, weight: .semibold))
                        Text("本地化文件工作台")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 16)

                    Divider()
                        .padding(.horizontal, 12)

                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(PageType.allCases) { page in
                            SidebarButton(
                                title: page.rawValue,
                                icon: page.icon,
                                isSelected: selectedPage == page
                            ) {
                                selectedPage = page
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 240)
            .toolbar(removing: .sidebarToggle)
        } detail: {
            // Keep each page mounted so opening Settings does not discard a translation draft.
            ZStack {
                pageContent(.individual) { InternationalizationPage() }
                pageContent(.directory) { InternationalizationPage1() }
                pageContent(.specific) { InternationalizationPage2() }
                pageContent(.settings) { SettingsPage() }
            }
            .frame(minWidth: 560, maxWidth: .infinity, minHeight: 400, maxHeight: .infinity)
        }
        .frame(minWidth: 800, minHeight: 600)
    }

    private func pageContent<Content: View>(_ page: PageType, @ViewBuilder content: () -> Content) -> some View {
        content()
            .opacity(selectedPage == page ? 1 : 0)
            .allowsHitTesting(selectedPage == page)
            .disabled(selectedPage != page)
            .accessibilityHidden(selectedPage != page)
    }
}

struct SidebarButton: View {
    let title: String
    let icon: String
    var isSelected: Bool
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundStyle(isSelected ? AppPalette.accent : Color.secondary)
                    .frame(width: 18)
                Text(title)
                    .font(.system(size: 13, weight: isSelected ? .medium : .regular))
            }
            .foregroundStyle(Color.primary)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 36)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.primary.opacity(0.09) : (isHovered ? Color.primary.opacity(0.05) : Color.clear))
            )
            // Plain buttons otherwise only hit-test their visible content.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

