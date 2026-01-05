import SwiftUI
import UniformTypeIdentifiers
import PDFKit

enum ThemeMode: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case sepia = "Sepia"
    
    var backgroundColor: Color {
        switch self {
        case .light: return Color.white
        case .dark: return Color(red: 0.15, green: 0.15, blue: 0.15)
        case .sepia: return Color(red: 0.96, green: 0.94, blue: 0.87)
        }
    }
    
    var textColor: Color {
        switch self {
        case .light: return Color.black
        case .dark: return Color(red: 0.9, green: 0.9, blue: 0.9)
        case .sepia: return Color(red: 0.3, green: 0.25, blue: 0.2)
        }
    }
    
    var secondaryTextColor: Color {
        switch self {
        case .light: return Color(white: 0.4)
        case .dark: return Color(white: 0.6)
        case .sepia: return Color(red: 0.5, green: 0.45, blue: 0.35)
        }
    }
    
    var tableHeaderBackground: Color {
        switch self {
        case .light: return Color(white: 0.93)
        case .dark: return Color(white: 0.2)
        case .sepia: return Color(red: 0.91, green: 0.87, blue: 0.78)
        }
    }
    
    var tableRowAlternate: Color {
        switch self {
        case .light: return Color(white: 0.97)
        case .dark: return Color(white: 0.17)
        case .sepia: return Color(red: 0.94, green: 0.91, blue: 0.83)
        }
    }
    
    var tableBorder: Color {
        switch self {
        case .light: return Color(white: 0.85)
        case .dark: return Color(white: 0.3)
        case .sepia: return Color(red: 0.8, green: 0.75, blue: 0.65)
        }
    }
    
    var codeBackground: Color {
        switch self {
        case .light: return Color(white: 0.95)
        case .dark: return Color(white: 0.1)
        case .sepia: return Color(red: 0.92, green: 0.88, blue: 0.8)
        }
    }
    
    var barBackground: Color {
        switch self {
        case .light: return Color(NSColor.windowBackgroundColor)
        case .dark: return Color(white: 0.12)
        case .sepia: return Color(red: 0.9, green: 0.86, blue: 0.78)
        }
    }
    
    var sidebarBackground: Color {
        switch self {
        case .light: return Color(white: 0.96)
        case .dark: return Color(white: 0.1)
        case .sepia: return Color(red: 0.93, green: 0.89, blue: 0.81)
        }
    }
    
    var nsBackgroundColor: NSColor {
        switch self {
        case .light: return .white
        case .dark: return NSColor(red: 0.15, green: 0.15, blue: 0.15, alpha: 1)
        case .sepia: return NSColor(red: 0.96, green: 0.94, blue: 0.87, alpha: 1)
        }
    }
    
    var nsTextColor: NSColor {
        switch self {
        case .light: return .black
        case .dark: return NSColor(white: 0.9, alpha: 1)
        case .sepia: return NSColor(red: 0.3, green: 0.25, blue: 0.2, alpha: 1)
        }
    }
}

enum FontFamily: String, CaseIterable {
    case system = "System"
    case serif = "Serif"
    case mono = "Monospace"
    
    func font(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch self {
        case .system: return .system(size: size, weight: weight, design: .default)
        case .serif: return .system(size: size, weight: weight, design: .serif)
        case .mono: return .system(size: size, weight: weight, design: .monospaced)
        }
    }
    
    func nsFont(size: CGFloat, weight: NSFont.Weight = .regular) -> NSFont {
        switch self {
        case .system: return NSFont.systemFont(ofSize: size, weight: weight)
        case .serif: return NSFont(name: "New York", size: size) ?? NSFont.systemFont(ofSize: size, weight: weight)
        case .mono: return NSFont.monospacedSystemFont(ofSize: size, weight: weight)
        }
    }
}

enum ViewMode: String, CaseIterable {
    case scroll = "Scroll"
    case page = "Page"
}

class ViewSettings: ObservableObject {
    @AppStorage("zoomLevel") var zoomLevel: Double = 1.0
    @AppStorage("baseFontSize") var baseFontSize: Double = 14
    @AppStorage("fontFamilyRaw") private var fontFamilyRaw: String = FontFamily.system.rawValue
    @AppStorage("themeModeRaw") private var themeModeRaw: String = ThemeMode.light.rawValue
    @AppStorage("maxContentWidth") var maxContentWidth: Double = 800
    @AppStorage("useMaxWidth") var useMaxWidth: Bool = true
    @AppStorage("viewModeRaw") private var viewModeRaw: String = ViewMode.scroll.rawValue
    @AppStorage("showSidebar") var showSidebar: Bool = true
    
    // Search highlighting
    @Published var searchHighlight: String = ""
    @Published var currentMatchIndex: Int = 0
    @Published var totalMatches: Int = 0
    
    var fontFamily: FontFamily {
        get { FontFamily(rawValue: fontFamilyRaw) ?? .system }
        set { fontFamilyRaw = newValue.rawValue }
    }
    
    var themeMode: ThemeMode {
        get { ThemeMode(rawValue: themeModeRaw) ?? .light }
        set { themeModeRaw = newValue.rawValue }
    }
    
    var viewMode: ViewMode {
        get { ViewMode(rawValue: viewModeRaw) ?? .scroll }
        set { viewModeRaw = newValue.rawValue }
    }
    
    var effectiveFontSize: CGFloat {
        CGFloat(baseFontSize * zoomLevel)
    }
    
    func zoomIn() {
        zoomLevel = min(zoomLevel + 0.1, 3.0)
    }
    
    func zoomOut() {
        zoomLevel = max(zoomLevel - 0.1, 0.5)
    }
    
    func resetZoom() {
        zoomLevel = 1.0
    }
    
    // Bindings for pickers
    var viewModeBinding: Binding<ViewMode> {
        Binding(
            get: { self.viewMode },
            set: { self.viewMode = $0 }
        )
    }
    
    var themeModeBinding: Binding<ThemeMode> {
        Binding(
            get: { self.themeMode },
            set: { self.themeMode = $0 }
        )
    }
    
    var fontFamilyBinding: Binding<FontFamily> {
        Binding(
            get: { self.fontFamily },
            set: { self.fontFamily = $0 }
        )
    }
}

// MARK: - Recent Files Manager

class RecentFilesManager: ObservableObject {
    @Published var recentFiles: [URL] = []
    private let maxRecentFiles = 10
    private let userDefaultsKey = "recentFileBookmarks"
    
    init() {
        loadRecentFiles()
    }
    
    func addFile(_ url: URL) {
        // Remove if already exists
        recentFiles.removeAll { $0.path == url.path }
        // Add to front
        recentFiles.insert(url, at: 0)
        // Trim to max
        if recentFiles.count > maxRecentFiles {
            recentFiles = Array(recentFiles.prefix(maxRecentFiles))
        }
        saveRecentFiles()
    }
    
    func clearRecentFiles() {
        recentFiles = []
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }
    
    private func loadRecentFiles() {
        guard let bookmarksData = UserDefaults.standard.array(forKey: userDefaultsKey) as? [Data] else {
            return
        }
        
        var loadedURLs: [URL] = []
        for bookmarkData in bookmarksData {
            do {
                var isStale = false
                let url = try URL(resolvingBookmarkData: bookmarkData, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale)
                
                if FileManager.default.fileExists(atPath: url.path) {
                    loadedURLs.append(url)
                }
            } catch {
                print("Failed to resolve bookmark: \(error)")
            }
        }
        recentFiles = loadedURLs
    }
    
    private func saveRecentFiles() {
        var bookmarksData: [Data] = []
        for url in recentFiles {
            do {
                let bookmarkData = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
                bookmarksData.append(bookmarkData)
            } catch {
                print("Failed to create bookmark for \(url): \(error)")
            }
        }
        UserDefaults.standard.set(bookmarksData, forKey: userDefaultsKey)
    }
    
    func startAccessingFile(_ url: URL) -> Bool {
        return url.startAccessingSecurityScopedResource()
    }
    
    func stopAccessingFile(_ url: URL) {
        url.stopAccessingSecurityScopedResource()
    }
}

// MARK: - Document Statistics

struct DocumentStats {
    let wordCount: Int
    let charCount: Int
    let readingTimeMinutes: Int
    
    init(markdown: String) {
        let text = markdown.replacingOccurrences(of: #"[#*`\[\]()_~>|]"#, with: "", options: .regularExpression)
        let words = text.split(whereSeparator: { $0.isWhitespace || $0.isNewline })
        wordCount = words.count
        charCount = text.count
        readingTimeMinutes = max(1, Int(ceil(Double(wordCount) / 220.0)))
    }
    
    var readingTimeText: String {
        if readingTimeMinutes == 1 {
            return "1 min read"
        } else {
            return "\(readingTimeMinutes) min read"
        }
    }
}

// MARK: - Table of Contents Entry

struct TOCEntry: Identifiable {
    let id = UUID()
    let level: Int
    let title: String
    let sectionIndex: Int
}

// MARK: - Section Model

struct DocumentSection: Identifiable {
    let id = UUID()
    let title: String
    let blocks: [MarkdownBlock]
}

// MARK: - Search Result

struct SearchResult: Identifiable {
    let id = UUID()
    let sectionIndex: Int
    let sectionTitle: String
    let matchedText: String
    let context: String
}

struct ContentView: View {
    @State private var markdownContent: String = ""
    @State private var currentFileName: String = "No file open"
    @State private var currentFileURL: URL?
    @State private var isDragging = false
    @State private var showSettings = false
    @State private var currentPage: Int = 0
    @State private var scrollTarget: Int?
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    @State private var searchResults: [SearchResult] = []
    @State private var showRecentFiles: Bool = false
    @State private var searchDebounceTask: Task<Void, Never>?
    @State private var cachedBlocks: [MarkdownBlock] = []
    @State private var cachedMarkdownHash: Int = 0
    @StateObject private var settings = ViewSettings()
    @StateObject private var recentFilesManager = RecentFilesManager()
    
    // Cached sections - only recompute when content changes
    var sections: [DocumentSection] {
        guard !markdownContent.isEmpty else { return [] }
        
        // Use cached blocks if content hasn't changed
        let currentHash = markdownContent.hashValue
        if currentHash == cachedMarkdownHash && !cachedBlocks.isEmpty {
            return splitIntoSections(cachedBlocks)
        }
        
        // Parse and cache
        let blocks = MarkdownParser.parseBlocks(markdownContent)
        DispatchQueue.main.async {
            self.cachedBlocks = blocks
            self.cachedMarkdownHash = currentHash
        }
        return splitIntoSections(blocks)
    }
    
    var tocEntries: [TOCEntry] {
        var entries: [TOCEntry] = []
        for (index, section) in sections.enumerated() {
            entries.append(TOCEntry(level: 2, title: section.title, sectionIndex: index))
        }
        return entries
    }
    
    var documentStats: DocumentStats {
        DocumentStats(markdown: markdownContent)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Top Toolbar
            topToolbar
            
            Divider()
            
            // Search bar (when visible)
            if showSearch {
                searchBar
                Divider()
            }
            
            // Main content area with optional sidebar
            if markdownContent.isEmpty {
                emptyState
            } else {
                HStack(spacing: 0) {
                    // Sidebar
                    if settings.showSidebar {
                        sidebarView
                        Divider()
                    }
                    
                    // Content
                    if settings.viewMode == .scroll {
                        scrollContent
                    } else {
                        pageContent
                    }
                }
            }
            
            // Bottom bar
            if !markdownContent.isEmpty {
                Divider()
                bottomBar
            }
        }
        .frame(minWidth: 700, minHeight: 400)
        .onDrop(of: [UTType.fileURL], isTargeted: $isDragging) { providers in
            handleDrop(providers: providers)
        }
        .onReceive(NotificationCenter.default.publisher(for: .openFile)) { _ in
            openFile()
        }
        .onReceive(NotificationCenter.default.publisher(for: .zoomIn)) { _ in
            settings.zoomIn()
        }
        .onReceive(NotificationCenter.default.publisher(for: .zoomOut)) { _ in
            settings.zoomOut()
        }
        .onReceive(NotificationCenter.default.publisher(for: .resetZoom)) { _ in
            settings.resetZoom()
        }
        .onReceive(NotificationCenter.default.publisher(for: .toggleSearch)) { _ in
            toggleSearch()
        }
        .onReceive(NotificationCenter.default.publisher(for: .exportPDF)) { _ in
            exportToPDF()
        }
        .onReceive(NotificationCenter.default.publisher(for: .toggleSidebar)) { _ in
            settings.showSidebar.toggle()
        }
        .environmentObject(settings)
        .preferredColorScheme(settings.themeMode == .dark ? .dark : .light)
    }
    
    // MARK: - Sidebar
    
    var sidebarView: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Contents")
                    .font(.headline)
                    .foregroundColor(settings.themeMode.textColor)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            
            Divider()
            
            // TOC List
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    ForEach(tocEntries) { entry in
                        Button(action: {
                            navigateToSection(entry.sectionIndex)
                        }) {
                            HStack {
                                Text(entry.title)
                                    .font(.system(size: 12))
                                    .foregroundColor(currentPage == entry.sectionIndex && settings.viewMode == .page ? .accentColor : settings.themeMode.textColor)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Spacer()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(currentPage == entry.sectionIndex && settings.viewMode == .page ? settings.themeMode.tableHeaderBackground : Color.clear)
                            .cornerRadius(4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .frame(width: 200)
        .background(settings.themeMode.sidebarBackground)
    }
    
    // MARK: - Search Bar
    
    var searchBar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(settings.themeMode.secondaryTextColor)
                    
                    TextField("Search in document...", text: $searchText)
                        .textFieldStyle(.plain)
                        .foregroundColor(settings.themeMode.textColor)
                        .onChange(of: searchText) { newValue in
                            // Cancel previous search task
                            searchDebounceTask?.cancel()
                            
                            // Debounce search by 300ms
                            searchDebounceTask = Task {
                                try? await Task.sleep(nanoseconds: 300_000_000)
                                if !Task.isCancelled {
                                    await MainActor.run {
                                        performSearch()
                                    }
                                }
                            }
                        }
                        .onSubmit {
                            if !searchResults.isEmpty {
                                goToNextMatch()
                            }
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            searchResults = []
                            settings.searchHighlight = ""
                            settings.totalMatches = 0
                            settings.currentMatchIndex = 0
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(settings.themeMode.secondaryTextColor)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(8)
                .background(settings.themeMode.codeBackground)
                .cornerRadius(8)
                
                // Match navigation
                if settings.totalMatches > 0 {
                    HStack(spacing: 8) {
                        Text("\(settings.currentMatchIndex + 1) of \(settings.totalMatches)")
                            .font(.caption)
                            .foregroundColor(settings.themeMode.secondaryTextColor)
                            .frame(minWidth: 60)
                        
                        Button(action: { goToPreviousMatch() }) {
                            Image(systemName: "chevron.up")
                                .foregroundColor(settings.themeMode.textColor)
                        }
                        .buttonStyle(.borderless)
                        .keyboardShortcut("g", modifiers: [.command, .shift])
                        
                        Button(action: { goToNextMatch() }) {
                            Image(systemName: "chevron.down")
                                .foregroundColor(settings.themeMode.textColor)
                        }
                        .buttonStyle(.borderless)
                        .keyboardShortcut("g", modifiers: .command)
                    }
                } else if !searchText.isEmpty {
                    Text("No matches")
                        .font(.caption)
                        .foregroundColor(settings.themeMode.secondaryTextColor)
                }
                
                Button("Done") {
                    showSearch = false
                    searchText = ""
                    searchResults = []
                    settings.searchHighlight = ""
                    settings.totalMatches = 0
                    settings.currentMatchIndex = 0
                }
                .foregroundColor(settings.themeMode.textColor)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(settings.themeMode.barBackground)
        }
    }
    
    // MARK: - Top Toolbar
    
    var topToolbar: some View {
        HStack {
            // Left side
            HStack {
                Button(action: { settings.showSidebar.toggle() }) {
                    Image(systemName: "sidebar.left")
                        .foregroundColor(settings.themeMode.textColor)
                }
                .buttonStyle(.borderless)
                .help("Toggle Sidebar")
                
                Text(currentFileName)
                    .font(.headline)
                    .foregroundColor(settings.themeMode.secondaryTextColor)
            }
            
            Spacer()
            
            // Center controls
            HStack(spacing: 8) {
                Picker("", selection: settings.viewModeBinding) {
                    ForEach(ViewMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
                .onChange(of: settings.viewMode) { _ in
                    currentPage = 0
                }
                
                Divider().frame(height: 16)
                
                // Zoom controls
                HStack(spacing: 4) {
                    Button(action: { settings.zoomOut() }) {
                        Image(systemName: "minus.magnifyingglass")
                            .foregroundColor(settings.themeMode.textColor)
                    }
                    .buttonStyle(.borderless)
                    .help("Zoom Out (⌘-)")
                    
                    Text("\(Int(settings.zoomLevel * 100))%")
                        .font(.caption)
                        .foregroundColor(settings.themeMode.textColor)
                        .frame(width: 40)
                    
                    Button(action: { settings.zoomIn() }) {
                        Image(systemName: "plus.magnifyingglass")
                            .foregroundColor(settings.themeMode.textColor)
                    }
                    .buttonStyle(.borderless)
                    .help("Zoom In (⌘+)")
                }
                
                Divider().frame(height: 16)
                
                Picker("", selection: settings.themeModeBinding) {
                    ForEach(ThemeMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 150)
            }
            
            Divider()
                .frame(height: 16)
                .padding(.horizontal, 8)
            
            // Right side buttons
            HStack(spacing: 8) {
                Button(action: { toggleSearch() }) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(settings.themeMode.textColor)
                }
                .buttonStyle(.borderless)
                .help("Search (⌘F)")
                
                Button(action: { showSettings.toggle() }) {
                    Image(systemName: "textformat.size")
                        .foregroundColor(settings.themeMode.textColor)
                }
                .buttonStyle(.borderless)
                .help("Font Settings")
                .popover(isPresented: $showSettings) {
                    SettingsPopover(settings: settings)
                }
                
                Menu {
                    if recentFilesManager.recentFiles.isEmpty {
                        Text("No Recent Files")
                    } else {
                        ForEach(recentFilesManager.recentFiles, id: \.self) { url in
                            Button(url.lastPathComponent) {
                                loadFile(from: url)
                            }
                        }
                        Divider()
                        Button("Clear Recent Files") {
                            recentFilesManager.clearRecentFiles()
                        }
                    }
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundColor(settings.themeMode.textColor)
                }
                .menuStyle(.borderlessButton)
                .frame(width: 24)
                .help("Recent Files")
                
                Button(action: openFile) {
                    Image(systemName: "doc.badge.plus")
                        .foregroundColor(settings.themeMode.textColor)
                }
                .buttonStyle(.borderless)
                .help("Open File (⌘O)")
                
                Button(action: exportToPDF) {
                    Image(systemName: "arrow.down.doc")
                        .foregroundColor(settings.themeMode.textColor)
                }
                .buttonStyle(.borderless)
                .help("Export to PDF (⌘E)")
                .disabled(markdownContent.isEmpty)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(settings.themeMode.barBackground)
    }
    
    // MARK: - Bottom Bar
    
    var bottomBar: some View {
        HStack {
            // Reading time and word count
            HStack(spacing: 16) {
                Label(documentStats.readingTimeText, systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(settings.themeMode.secondaryTextColor)
                
                Text("\(documentStats.wordCount) words")
                    .font(.caption)
                    .foregroundColor(settings.themeMode.secondaryTextColor)
            }
            
            Spacer()
            
            if settings.viewMode == .page && sections.count > 0 {
                // Page navigation
                HStack(spacing: 12) {
                    Button(action: { goToPreviousPage() }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(currentPage == 0 ? settings.themeMode.secondaryTextColor.opacity(0.5) : settings.themeMode.textColor)
                    }
                    .buttonStyle(.borderless)
                    .disabled(currentPage == 0)
                    .keyboardShortcut(.leftArrow, modifiers: [])
                    
                    Text("Page \(currentPage + 1) of \(sections.count)")
                        .font(.caption)
                        .foregroundColor(settings.themeMode.textColor)
                        .frame(minWidth: 100)
                    
                    Button(action: { goToNextPage() }) {
                        Image(systemName: "chevron.right")
                            .foregroundColor(currentPage >= sections.count - 1 ? settings.themeMode.secondaryTextColor.opacity(0.5) : settings.themeMode.textColor)
                    }
                    .buttonStyle(.borderless)
                    .disabled(currentPage >= sections.count - 1)
                    .keyboardShortcut(.rightArrow, modifiers: [])
                }
                
                Divider()
                    .frame(height: 16)
                    .padding(.horizontal, 8)
                
                Text(sections.indices.contains(currentPage) ? sections[currentPage].title : "")
                    .font(.caption)
                    .foregroundColor(settings.themeMode.secondaryTextColor)
                    .lineLimit(1)
                    .frame(maxWidth: 200, alignment: .trailing)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(settings.themeMode.barBackground)
    }
    
    // MARK: - Content Views
    
    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 64))
                .foregroundColor(settings.themeMode.secondaryTextColor)
            Text("Drop a Markdown file here")
                .font(.title2)
                .foregroundColor(settings.themeMode.secondaryTextColor)
            Text("or press ⌘O to open")
                .font(.subheadline)
                .foregroundColor(settings.themeMode.secondaryTextColor.opacity(0.7))
            
            if !recentFilesManager.recentFiles.isEmpty {
                Divider()
                    .frame(width: 200)
                    .padding(.vertical, 8)
                
                Text("Recent Files")
                    .font(.caption)
                    .foregroundColor(settings.themeMode.secondaryTextColor)
                
                VStack(spacing: 4) {
                    ForEach(recentFilesManager.recentFiles.prefix(5), id: \.self) { url in
                        Button(action: { loadFile(from: url) }) {
                            Text(url.lastPathComponent)
                                .font(.system(size: 13))
                                .foregroundColor(.accentColor)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isDragging ? Color.accentColor.opacity(0.1) : settings.themeMode.backgroundColor)
    }
    
    var scrollContent: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(sections.enumerated()), id: \.offset) { index, section in
                        let footnotes = MarkdownParser.extractFootnotes(from: section.blocks)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(section.blocks.enumerated()), id: \.offset) { blockIndex, block in
                                MarkdownBlockView(block: block, settings: settings, footnotes: footnotes)
                            }
                        }
                        .id(index)
                    }
                }
                .frame(maxWidth: settings.useMaxWidth ? settings.maxContentWidth : .infinity, alignment: .leading)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .background(settings.themeMode.backgroundColor)
            .onChange(of: scrollTarget) { target in
                if let target = target {
                    withAnimation {
                        proxy.scrollTo(target, anchor: .top)
                    }
                    scrollTarget = nil
                }
            }
        }
    }
    
    var pageContent: some View {
        ZStack {
            if sections.indices.contains(currentPage) {
                ScrollView {
                    let section = sections[currentPage]
                    let footnotes = MarkdownParser.extractFootnotes(from: section.blocks)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(section.blocks.enumerated()), id: \.offset) { index, block in
                            MarkdownBlockView(block: block, settings: settings, footnotes: footnotes)
                        }
                    }
                    .frame(maxWidth: settings.useMaxWidth ? settings.maxContentWidth : .infinity, alignment: .leading)
                    .padding(24)
                    .frame(maxWidth: .infinity)
                }
                .id(currentPage)
            }
        }
        .background(settings.themeMode.backgroundColor)
        .gesture(
            DragGesture(minimumDistance: 50)
                .onEnded { value in
                    if value.translation.width < -50 {
                        goToNextPage()
                    } else if value.translation.width > 50 {
                        goToPreviousPage()
                    }
                }
        )
    }
    
    // MARK: - Navigation
    
    private func navigateToSection(_ index: Int) {
        if settings.viewMode == .page {
            withAnimation(.easeInOut(duration: 0.2)) {
                currentPage = index
            }
        } else {
            scrollTarget = index
        }
    }
    
    private func goToNextPage() {
        if currentPage < sections.count - 1 {
            withAnimation(.easeInOut(duration: 0.2)) {
                currentPage += 1
            }
        }
    }
    
    private func goToPreviousPage() {
        if currentPage > 0 {
            withAnimation(.easeInOut(duration: 0.2)) {
                currentPage -= 1
            }
        }
    }
    
    // MARK: - Search
    
    private func toggleSearch() {
        showSearch.toggle()
        if !showSearch {
            searchText = ""
            searchResults = []
            settings.searchHighlight = ""
            settings.totalMatches = 0
            settings.currentMatchIndex = 0
        }
    }
    
    private func performSearch() {
        guard !searchText.isEmpty, searchText.count >= 2 else {
            searchResults = []
            settings.searchHighlight = ""
            settings.totalMatches = 0
            settings.currentMatchIndex = 0
            return
        }
        
        var results: [SearchResult] = []
        let query = searchText.lowercased()
        var totalCount = 0
        
        for (index, section) in sections.enumerated() {
            for block in section.blocks {
                let text = blockToPlainText(block)
                let matches = countMatches(in: text, query: query)
                if matches > 0 {
                    totalCount += matches
                    let context = extractContext(from: text, query: query)
                    results.append(SearchResult(
                        sectionIndex: index,
                        sectionTitle: section.title,
                        matchedText: searchText,
                        context: context
                    ))
                }
            }
        }
        
        searchResults = results
        settings.searchHighlight = searchText
        settings.totalMatches = totalCount
        settings.currentMatchIndex = totalCount > 0 ? 0 : 0
        
        // Navigate to first match
        if let firstResult = results.first {
            navigateToSection(firstResult.sectionIndex)
        }
    }
    
    private func countMatches(in text: String, query: String) -> Int {
        var count = 0
        var searchRange = text.lowercased().startIndex..<text.lowercased().endIndex
        while let range = text.lowercased().range(of: query, range: searchRange) {
            count += 1
            searchRange = range.upperBound..<text.lowercased().endIndex
        }
        return count
    }
    
    private func goToNextMatch() {
        guard settings.totalMatches > 0 else { return }
        settings.currentMatchIndex = (settings.currentMatchIndex + 1) % settings.totalMatches
        navigateToMatchIndex(settings.currentMatchIndex)
    }
    
    private func goToPreviousMatch() {
        guard settings.totalMatches > 0 else { return }
        settings.currentMatchIndex = (settings.currentMatchIndex - 1 + settings.totalMatches) % settings.totalMatches
        navigateToMatchIndex(settings.currentMatchIndex)
    }
    
    private func navigateToMatchIndex(_ index: Int) {
        // Find which section contains this match index
        var runningCount = 0
        let query = searchText.lowercased()
        
        for (sectionIndex, section) in sections.enumerated() {
            for block in section.blocks {
                let text = blockToPlainText(block)
                let matches = countMatches(in: text, query: query)
                if runningCount + matches > index {
                    navigateToSection(sectionIndex)
                    return
                }
                runningCount += matches
            }
        }
    }
    
    private func blockToPlainText(_ block: MarkdownBlock) -> String {
        switch block {
        case .heading(_, let content): return content
        case .paragraph(let content): return content
        case .codeBlock(_, let code): return code
        case .blockquote(let content): return content
        case .unorderedList(let items): return items.map { $0.content }.joined(separator: " ")
        case .orderedList(let items): return items.map { $0.content }.joined(separator: " ")
        case .table(let headers, _, let rows): return (headers + rows.flatMap { $0 }).joined(separator: " ")
        case .footnoteDefinition(_, let content): return content
        case .math(let content, _): return content
        case .image(let alt, _): return alt
        case .horizontalRule: return ""
        }
    }
    
    private func extractContext(from text: String, query: String) -> String {
        guard let range = text.lowercased().range(of: query) else {
            return String(text.prefix(50))
        }
        
        let matchStart = text.distance(from: text.startIndex, to: range.lowerBound)
        let contextStart = max(0, matchStart - 20)
        let contextEnd = min(text.count, matchStart + query.count + 30)
        
        let startIndex = text.index(text.startIndex, offsetBy: contextStart)
        let endIndex = text.index(text.startIndex, offsetBy: contextEnd)
        
        var context = String(text[startIndex..<endIndex])
        if contextStart > 0 { context = "..." + context }
        if contextEnd < text.count { context = context + "..." }
        
        return context
    }
    
    // MARK: - Section Splitting
    
    private func splitIntoSections(_ blocks: [MarkdownBlock]) -> [DocumentSection] {
        var sections: [DocumentSection] = []
        var currentBlocks: [MarkdownBlock] = []
        var currentTitle = "Introduction"
        
        for block in blocks {
            if case .heading(let level, let content) = block, level == 2 {
                if !currentBlocks.isEmpty {
                    sections.append(DocumentSection(title: currentTitle, blocks: currentBlocks))
                    currentBlocks = []
                }
                currentTitle = content
                currentBlocks.append(block)
            } else {
                currentBlocks.append(block)
            }
        }
        
        if !currentBlocks.isEmpty {
            sections.append(DocumentSection(title: currentTitle, blocks: currentBlocks))
        }
        
        if sections.isEmpty && !blocks.isEmpty {
            sections.append(DocumentSection(title: "Document", blocks: blocks))
        }
        
        return sections
    }
    
    // MARK: - File Handling
    
    private func openFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [
            UTType(filenameExtension: "md") ?? .plainText,
            UTType(filenameExtension: "markdown") ?? .plainText,
            .plainText
        ]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        
        if panel.runModal() == .OK, let url = panel.url {
            loadFile(from: url)
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, error in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            
            DispatchQueue.main.async {
                loadFile(from: url)
            }
        }
        return true
    }
    
    private func loadFile(from url: URL) {
        // Start accessing security-scoped resource for bookmarked files
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            markdownContent = content
            currentFileName = url.lastPathComponent
            currentFileURL = url
            currentPage = 0
            recentFilesManager.addFile(url)
        } catch {
            print("Error loading file: \(error)")
        }
    }
    
    // MARK: - PDF Export
    
    private func exportToPDF() {
        guard !markdownContent.isEmpty else { return }
        
        DispatchQueue.main.async {
            let savePanel = NSSavePanel()
            savePanel.allowedContentTypes = [.pdf]
            savePanel.nameFieldStringValue = self.currentFileName.replacingOccurrences(of: ".md", with: ".pdf")
            
            savePanel.begin { response in
                if response == .OK, let url = savePanel.url {
                    self.createPDF(at: url)
                }
            }
        }
    }
    
    private func createPDF(at url: URL) {
        let pageWidth: CGFloat = 612  // Letter size
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 72  // 1 inch margins
        let contentWidth = pageWidth - (margin * 2)
        
        // Build attributed string with proper formatting
        let fullAttributedString = NSMutableAttributedString()
        let blocks = MarkdownParser.parseBlocks(markdownContent)
        
        let textColor = settings.themeMode.nsTextColor
        let baseSize: CGFloat = 12
        
        for block in blocks {
            switch block {
            case .heading(let level, let content):
                let sizes: [CGFloat] = [21, 18, 15, 13, 12, 11]
                let fontSize = sizes[min(level - 1, 5)]
                
                let headingStyle = NSMutableParagraphStyle()
                headingStyle.paragraphSpacingBefore = fontSize
                headingStyle.paragraphSpacing = fontSize * 0.5
                
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.boldSystemFont(ofSize: fontSize),
                    .foregroundColor: textColor,
                    .paragraphStyle: headingStyle
                ]
                fullAttributedString.append(NSAttributedString(string: content + "\n", attributes: attrs))
                
            case .paragraph(let content):
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.paragraphSpacing = baseSize * 0.8
                paragraphStyle.lineSpacing = 4
                
                // Parse inline formatting
                let styledText = parseInlineFormatting(content, baseSize: baseSize, textColor: textColor)
                styledText.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: styledText.length))
                fullAttributedString.append(styledText)
                fullAttributedString.append(NSAttributedString(string: "\n"))
                
            case .codeBlock(let language, let code):
                let codeStyle = NSMutableParagraphStyle()
                codeStyle.paragraphSpacingBefore = 8
                codeStyle.paragraphSpacing = 8
                
                let codeFont = NSFont.monospacedSystemFont(ofSize: 10, weight: .regular)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: codeFont,
                    .foregroundColor: textColor,
                    .backgroundColor: NSColor(white: 0.95, alpha: 1),
                    .paragraphStyle: codeStyle
                ]
                fullAttributedString.append(NSAttributedString(string: code + "\n\n", attributes: attrs))
                
            case .blockquote(let content):
                let quoteStyle = NSMutableParagraphStyle()
                quoteStyle.firstLineHeadIndent = 20
                quoteStyle.headIndent = 20
                quoteStyle.paragraphSpacing = 8
                
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont(name: "Georgia-Italic", size: baseSize) ?? NSFont.systemFont(ofSize: baseSize),
                    .foregroundColor: NSColor.darkGray,
                    .paragraphStyle: quoteStyle
                ]
                fullAttributedString.append(NSAttributedString(string: content + "\n\n", attributes: attrs))
                
            case .unorderedList(let items):
                let listStyle = NSMutableParagraphStyle()
                listStyle.firstLineHeadIndent = 20
                listStyle.headIndent = 35
                listStyle.paragraphSpacing = 4
                
                for item in items {
                    let styledItem = parseInlineFormatting(item.content, baseSize: baseSize, textColor: textColor)
                    let bulletString = NSMutableAttributedString(string: "•  ", attributes: [
                        .font: NSFont.systemFont(ofSize: baseSize),
                        .foregroundColor: textColor
                    ])
                    bulletString.append(styledItem)
                    bulletString.append(NSAttributedString(string: "\n"))
                    bulletString.addAttribute(.paragraphStyle, value: listStyle, range: NSRange(location: 0, length: bulletString.length))
                    fullAttributedString.append(bulletString)
                }
                fullAttributedString.append(NSAttributedString(string: "\n"))
                
            case .orderedList(let items):
                let listStyle = NSMutableParagraphStyle()
                listStyle.firstLineHeadIndent = 20
                listStyle.headIndent = 35
                listStyle.paragraphSpacing = 4
                
                for (index, item) in items.enumerated() {
                    let styledItem = parseInlineFormatting(item.content, baseSize: baseSize, textColor: textColor)
                    let numberString = NSMutableAttributedString(string: "\(index + 1).  ", attributes: [
                        .font: NSFont.systemFont(ofSize: baseSize),
                        .foregroundColor: textColor
                    ])
                    numberString.append(styledItem)
                    numberString.append(NSAttributedString(string: "\n"))
                    numberString.addAttribute(.paragraphStyle, value: listStyle, range: NSRange(location: 0, length: numberString.length))
                    fullAttributedString.append(numberString)
                }
                fullAttributedString.append(NSAttributedString(string: "\n"))
                
            case .horizontalRule:
                let hrStyle = NSMutableParagraphStyle()
                hrStyle.paragraphSpacingBefore = 12
                hrStyle.paragraphSpacing = 12
                hrStyle.alignment = .center
                
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont.systemFont(ofSize: baseSize),
                    .foregroundColor: NSColor.lightGray,
                    .paragraphStyle: hrStyle
                ]
                fullAttributedString.append(NSAttributedString(string: String(repeating: "─", count: 30) + "\n", attributes: attrs))
                
            case .table(let headers, let alignments, let rows):
                let tableStyle = NSMutableParagraphStyle()
                tableStyle.paragraphSpacing = 4
                
                let headerFont = NSFont.boldSystemFont(ofSize: 11)
                let cellFont = NSFont.monospacedSystemFont(ofSize: 10, weight: .regular)
                
                // Headers
                let headerText = headers.joined(separator: "  |  ")
                fullAttributedString.append(NSAttributedString(string: headerText + "\n", attributes: [
                    .font: headerFont,
                    .foregroundColor: textColor,
                    .paragraphStyle: tableStyle
                ]))
                
                // Separator
                let separatorLength = min(headerText.count, 50)
                fullAttributedString.append(NSAttributedString(string: String(repeating: "─", count: separatorLength) + "\n", attributes: [
                    .font: cellFont,
                    .foregroundColor: NSColor.gray,
                    .paragraphStyle: tableStyle
                ]))
                
                // Rows
                for row in rows {
                    let rowText = row.joined(separator: "  |  ")
                    fullAttributedString.append(NSAttributedString(string: rowText + "\n", attributes: [
                        .font: cellFont,
                        .foregroundColor: textColor,
                        .paragraphStyle: tableStyle
                    ]))
                }
                fullAttributedString.append(NSAttributedString(string: "\n"))
                
            case .image(let alt, _):
                let imageStyle = NSMutableParagraphStyle()
                imageStyle.alignment = .center
                imageStyle.paragraphSpacing = 8
                
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: NSFont(name: "Georgia-Italic", size: 10) ?? NSFont.systemFont(ofSize: 10),
                    .foregroundColor: NSColor.darkGray,
                    .paragraphStyle: imageStyle
                ]
                fullAttributedString.append(NSAttributedString(string: "[Image: \(alt)]\n\n", attributes: attrs))
                
            default:
                break
            }
        }
        
        // Create PDF using Core Text
        var mediaBox = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        guard let consumer = CGDataConsumer(url: url as CFURL),
              let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else {
            print("Could not create PDF context")
            return
        }
        
        let framesetter = CTFramesetterCreateWithAttributedString(fullAttributedString)
        
        var currentIndex = 0
        let textLength = fullAttributedString.length
        
        while currentIndex < textLength {
            context.beginPDFPage(nil)
            
            // Fill background
            context.setFillColor(settings.themeMode.nsBackgroundColor.cgColor)
            context.fill(CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight))
            
            let frameRect = CGRect(x: margin, y: margin, width: contentWidth, height: pageHeight - margin * 2)
            let framePath = CGPath(rect: frameRect, transform: nil)
            
            let frameRange = CFRange(location: currentIndex, length: 0)
            let frame = CTFramesetterCreateFrame(framesetter, frameRange, framePath, nil)
            
            CTFrameDraw(frame, context)
            
            let visibleRange = CTFrameGetVisibleStringRange(frame)
            currentIndex += visibleRange.length
            
            context.endPDFPage()
            
            if visibleRange.length == 0 {
                break
            }
        }
        
        context.closePDF()
        
        // Open the PDF
        DispatchQueue.main.async {
            NSWorkspace.shared.open(url)
        }
    }
    
    // Helper to parse inline markdown formatting
    private func parseInlineFormatting(_ text: String, baseSize: CGFloat, textColor: NSColor) -> NSMutableAttributedString {
        let result = NSMutableAttributedString()
        var remaining = text
        
        let baseAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: baseSize),
            .foregroundColor: textColor
        ]
        
        // Process text looking for formatting patterns
        while !remaining.isEmpty {
            // Bold+Italic ***text***
            if let match = remaining.range(of: #"\*\*\*(.+?)\*\*\*"#, options: .regularExpression) {
                let beforeMatch = String(remaining[remaining.startIndex..<match.lowerBound])
                if !beforeMatch.isEmpty {
                    result.append(NSAttributedString(string: beforeMatch, attributes: baseAttrs))
                }
                
                let content = String(remaining[match]).replacingOccurrences(of: "***", with: "")
                let boldItalicFont = NSFontManager.shared.font(withFamily: "Helvetica", traits: [.boldFontMask, .italicFontMask], weight: 0, size: baseSize) ?? NSFont.boldSystemFont(ofSize: baseSize)
                result.append(NSAttributedString(string: content, attributes: [
                    .font: boldItalicFont,
                    .foregroundColor: textColor
                ]))
                
                remaining = String(remaining[match.upperBound...])
                continue
            }
            
            // Bold **text**
            if let match = remaining.range(of: #"\*\*(.+?)\*\*"#, options: .regularExpression) {
                let beforeMatch = String(remaining[remaining.startIndex..<match.lowerBound])
                if !beforeMatch.isEmpty {
                    result.append(NSAttributedString(string: beforeMatch, attributes: baseAttrs))
                }
                
                let content = String(remaining[match]).replacingOccurrences(of: "**", with: "")
                result.append(NSAttributedString(string: content, attributes: [
                    .font: NSFont.boldSystemFont(ofSize: baseSize),
                    .foregroundColor: textColor
                ]))
                
                remaining = String(remaining[match.upperBound...])
                continue
            }
            
            // Italic *text*
            if let match = remaining.range(of: #"\*(.+?)\*"#, options: .regularExpression) {
                let beforeMatch = String(remaining[remaining.startIndex..<match.lowerBound])
                if !beforeMatch.isEmpty {
                    result.append(NSAttributedString(string: beforeMatch, attributes: baseAttrs))
                }
                
                let content = String(remaining[match]).replacingOccurrences(of: "*", with: "")
                let italicFont = NSFontManager.shared.font(withFamily: "Helvetica", traits: .italicFontMask, weight: 5, size: baseSize) ?? NSFont.systemFont(ofSize: baseSize)
                result.append(NSAttributedString(string: content, attributes: [
                    .font: italicFont,
                    .foregroundColor: textColor
                ]))
                
                remaining = String(remaining[match.upperBound...])
                continue
            }
            
            // Inline code `text`
            if let match = remaining.range(of: #"`(.+?)`"#, options: .regularExpression) {
                let beforeMatch = String(remaining[remaining.startIndex..<match.lowerBound])
                if !beforeMatch.isEmpty {
                    result.append(NSAttributedString(string: beforeMatch, attributes: baseAttrs))
                }
                
                let content = String(remaining[match]).replacingOccurrences(of: "`", with: "")
                result.append(NSAttributedString(string: content, attributes: [
                    .font: NSFont.monospacedSystemFont(ofSize: baseSize - 1, weight: .regular),
                    .foregroundColor: NSColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 1),
                    .backgroundColor: NSColor(white: 0.95, alpha: 1)
                ]))
                
                remaining = String(remaining[match.upperBound...])
                continue
            }
            
            // Link [text](url)
            if let match = remaining.range(of: #"\[(.+?)\]\((.+?)\)"#, options: .regularExpression) {
                let beforeMatch = String(remaining[remaining.startIndex..<match.lowerBound])
                if !beforeMatch.isEmpty {
                    result.append(NSAttributedString(string: beforeMatch, attributes: baseAttrs))
                }
                
                let fullMatch = String(remaining[match])
                if let textMatch = fullMatch.range(of: #"\[(.+?)\]"#, options: .regularExpression) {
                    let linkText = String(fullMatch[textMatch]).replacingOccurrences(of: "[", with: "").replacingOccurrences(of: "]", with: "")
                    result.append(NSAttributedString(string: linkText, attributes: [
                        .font: NSFont.systemFont(ofSize: baseSize),
                        .foregroundColor: NSColor.systemBlue,
                        .underlineStyle: NSUnderlineStyle.single.rawValue
                    ]))
                }
                
                remaining = String(remaining[match.upperBound...])
                continue
            }
            
            // No more patterns found, append remaining text
            result.append(NSAttributedString(string: remaining, attributes: baseAttrs))
            break
        }
        
        return result
    }
}

struct SettingsPopover: View {
    @ObservedObject var settings: ViewSettings
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Display Settings")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Font")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Picker("", selection: settings.fontFamilyBinding) {
                    ForEach(FontFamily.allCases, id: \.self) { family in
                        Text(family.rawValue).tag(family)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Base Font Size: \(Int(settings.baseFontSize))pt")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Slider(value: $settings.baseFontSize, in: 10...24, step: 1)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Toggle("Limit Content Width", isOn: $settings.useMaxWidth)
                    .font(.caption)
                if settings.useMaxWidth {
                    HStack {
                        Text("Max Width: \(Int(settings.maxContentWidth))px")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Slider(value: $settings.maxContentWidth, in: 500...1200, step: 50)
                }
            }
            
            Divider()
            
            Button("Reset to Defaults") {
                settings.zoomLevel = 1.0
                settings.baseFontSize = 14
                settings.fontFamily = .system
                settings.maxContentWidth = 800
                settings.useMaxWidth = true
            }
            .font(.caption)
        }
        .padding()
        .frame(width: 250)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
