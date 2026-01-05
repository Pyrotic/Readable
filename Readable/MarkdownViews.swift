import SwiftUI
import AppKit

// MARK: - Markdown Content View

struct MarkdownContentView: View {
    let markdown: String
    @ObservedObject var settings: ViewSettings
    
    var body: some View {
        let blocks = MarkdownParser.parseBlocks(markdown)
        let footnotes = MarkdownParser.extractFootnotes(from: blocks)
        
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                MarkdownBlockView(block: block, settings: settings, footnotes: footnotes)
            }
        }
    }
}

// MARK: - Block View

struct MarkdownBlockView: View {
    let block: MarkdownBlock
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var body: some View {
        switch block {
        case .heading(let level, let content):
            HeadingView(level: level, content: content, settings: settings, footnotes: footnotes)
            
        case .paragraph(let content):
            Text(MarkdownParser.parseInlineContent(content, settings: settings, footnotes: footnotes))
                .textSelection(.enabled)
                .lineSpacing(4)
            
        case .codeBlock(let language, let code):
            CodeBlockView(language: language, code: code, settings: settings)
            
        case .blockquote(let content):
            BlockquoteView(content: content, settings: settings, footnotes: footnotes)
            
        case .unorderedList(let items):
            ListViewUnordered(items: items, settings: settings, footnotes: footnotes)
            
        case .orderedList(let items):
            ListViewOrdered(items: items, settings: settings, footnotes: footnotes)
            
        case .table(let headers, let alignments, let rows):
            TableView(headers: headers, alignments: alignments, rows: rows, settings: settings, footnotes: footnotes)
            
        case .horizontalRule:
            Divider()
                .padding(.vertical, 8)
            
        case .image(let alt, let url):
            ImageBlockView(alt: alt, url: url, settings: settings)
            
        case .footnoteDefinition(let id, let content):
            FootnoteDefinitionView(id: id, content: content, settings: settings, footnotes: footnotes)
            
        case .math(let content, let isBlock):
            MathView(content: content, isBlock: isBlock, settings: settings)
        }
    }
}

// MARK: - Heading View

struct HeadingView: View {
    let level: Int
    let content: String
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    // Font scales for each heading level
    var fontScale: CGFloat {
        switch level {
        case 1: return 2.2
        case 2: return 1.7
        case 3: return 1.4
        case 4: return 1.2
        case 5: return 1.1
        default: return 1.0
        }
    }
    
    var fontWeight: Font.Weight {
        switch level {
        case 1, 2: return .bold
        case 3, 4: return .semibold
        default: return .medium
        }
    }
    
    // Top padding to create visual separation
    var topPadding: CGFloat {
        switch level {
        case 1: return 24
        case 2: return 20
        case 3: return 16
        case 4: return 12
        default: return 8
        }
    }
    
    // Bottom padding
    var bottomPadding: CGFloat {
        switch level {
        case 1: return 8
        case 2: return 6
        default: return 4
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(MarkdownParser.parseInlineContentForHeading(content, settings: settings, footnotes: footnotes, scale: fontScale, weight: fontWeight))
                .foregroundColor(settings.themeMode.textColor)
                .textSelection(.enabled)
                .padding(.top, topPadding)
                .padding(.bottom, bottomPadding)
            
            // Underline for H1 and H2
            if level == 1 {
                Rectangle()
                    .fill(settings.themeMode.textColor.opacity(0.3))
                    .frame(height: 2)
                    .padding(.bottom, 8)
            } else if level == 2 {
                Rectangle()
                    .fill(settings.themeMode.textColor.opacity(0.15))
                    .frame(height: 1)
                    .padding(.bottom, 6)
            }
        }
    }
}

// MARK: - Code Block View

struct CodeBlockView: View {
    let language: String?
    let code: String
    @ObservedObject var settings: ViewSettings
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Language label
            if let lang = language, !lang.isEmpty {
                Text(lang.uppercased())
                    .font(.system(size: settings.effectiveFontSize * 0.7, weight: .medium, design: .monospaced))
                    .foregroundColor(settings.themeMode.secondaryTextColor)
                    .padding(.horizontal, 12)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
            }
            
            // Code content
            Text(SyntaxHighlighter.highlight(code, language: language, settings: settings))
                .textSelection(.enabled)
                .padding(.horizontal, 12)
                .padding(.vertical, language != nil ? 8 : 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(settings.themeMode.codeBackground)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(settings.themeMode.tableBorder, lineWidth: 1)
        )
    }
}

// MARK: - Blockquote View

struct BlockquoteView: View {
    let content: String
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Color.accentColor.opacity(0.6))
                .frame(width: 4)
            
            Text(MarkdownParser.parseInlineContent(content, settings: settings, footnotes: footnotes))
                .font(settings.fontFamily.font(size: settings.effectiveFontSize))
                .foregroundColor(settings.themeMode.secondaryTextColor)
                .italic()
                .textSelection(.enabled)
                .lineSpacing(3)
        }
        .padding(.vertical, 4)
        .padding(.leading, 4)
    }
}

// MARK: - List Views

struct ListViewUnordered: View {
    let items: [ListItem]
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 10) {
                    if let checked = item.isChecked {
                        Image(systemName: checked ? "checkmark.square.fill" : "square")
                            .foregroundColor(checked ? .accentColor : settings.themeMode.secondaryTextColor)
                            .font(.system(size: settings.effectiveFontSize))
                            .frame(width: 20)
                    } else {
                        Text("•")
                            .font(settings.fontFamily.font(size: settings.effectiveFontSize * 1.2))
                            .foregroundColor(settings.themeMode.secondaryTextColor)
                            .frame(width: 20)
                    }
                    
                    Text(MarkdownParser.parseInlineContent(item.content, settings: settings, footnotes: footnotes))
                        .textSelection(.enabled)
                        .lineSpacing(3)
                }
                .padding(.leading, 8)
            }
        }
    }
}

struct ListViewOrdered: View {
    let items: [ListItem]
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 8) {
                    Text("\(index + 1).")
                        .font(settings.fontFamily.font(size: settings.effectiveFontSize, weight: .medium))
                        .foregroundColor(settings.themeMode.secondaryTextColor)
                        .frame(width: 28, alignment: .trailing)
                    
                    if let checked = item.isChecked {
                        Image(systemName: checked ? "checkmark.square.fill" : "square")
                            .foregroundColor(checked ? .accentColor : settings.themeMode.secondaryTextColor)
                            .font(.system(size: settings.effectiveFontSize))
                    }
                    
                    Text(MarkdownParser.parseInlineContent(item.content, settings: settings, footnotes: footnotes))
                        .textSelection(.enabled)
                        .lineSpacing(3)
                }
                .padding(.leading, 8)
            }
        }
    }
}

// MARK: - Table View

enum TableAlignment {
    case left, center, right
}

struct TableView: View {
    let headers: [String]
    let alignments: [TableAlignment]
    let rows: [[String]]
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header row
            HStack(spacing: 0) {
                ForEach(Array(headers.enumerated()), id: \.offset) { index, header in
                    TableCell(
                        content: header,
                        isHeader: true,
                        alignment: index < alignments.count ? alignments[index] : .left,
                        settings: settings,
                        footnotes: footnotes
                    )
                    
                    if index < headers.count - 1 {
                        Divider()
                    }
                }
            }
            .background(settings.themeMode.tableHeaderBackground)
            
            Divider()
                .background(settings.themeMode.tableBorder)
            
            // Data rows
            ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, row in
                HStack(spacing: 0) {
                    ForEach(Array(headers.indices), id: \.self) { colIndex in
                        TableCell(
                            content: colIndex < row.count ? row[colIndex] : "",
                            isHeader: false,
                            alignment: colIndex < alignments.count ? alignments[colIndex] : .left,
                            settings: settings,
                            footnotes: footnotes
                        )
                        
                        if colIndex < headers.count - 1 {
                            Divider()
                        }
                    }
                }
                .background(rowIndex % 2 == 1 ? settings.themeMode.tableRowAlternate : Color.clear)
                
                if rowIndex < rows.count - 1 {
                    Divider()
                        .background(settings.themeMode.tableBorder)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(settings.themeMode.tableBorder, lineWidth: 1)
        )
        .cornerRadius(8)
    }
}

struct TableCell: View {
    let content: String
    let isHeader: Bool
    let alignment: TableAlignment
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var textAlignment: TextAlignment {
        switch alignment {
        case .left: return .leading
        case .center: return .center
        case .right: return .trailing
        }
    }
    
    var frameAlignment: Alignment {
        switch alignment {
        case .left: return .leading
        case .center: return .center
        case .right: return .trailing
        }
    }
    
    var body: some View {
        Text(MarkdownParser.parseInlineContent(content, settings: settings, footnotes: footnotes))
            .font(settings.fontFamily.font(size: settings.effectiveFontSize, weight: isHeader ? .semibold : .regular))
            .foregroundColor(settings.themeMode.textColor)
            .multilineTextAlignment(textAlignment)
            .frame(maxWidth: .infinity, alignment: frameAlignment)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .textSelection(.enabled)
    }
}

// MARK: - Image View

struct ImageBlockView: View {
    let alt: String
    let url: String
    @ObservedObject var settings: ViewSettings
    
    @State private var loadedImage: NSImage?
    @State private var isLoading = true
    @State private var loadError: String?
    
    var body: some View {
        VStack(alignment: .center, spacing: 8) {
            if let image = loadedImage {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: min(image.size.width, settings.useMaxWidth ? settings.maxContentWidth - 48 : 600))
                    .cornerRadius(8)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                
                if !alt.isEmpty {
                    Text(alt)
                        .font(settings.fontFamily.font(size: settings.effectiveFontSize * 0.85))
                        .foregroundColor(settings.themeMode.secondaryTextColor)
                        .italic()
                }
            } else if isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Loading image...")
                        .font(settings.fontFamily.font(size: settings.effectiveFontSize * 0.85))
                        .foregroundColor(settings.themeMode.secondaryTextColor)
                }
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .background(settings.themeMode.codeBackground)
                .cornerRadius(8)
            } else if let error = loadError {
                VStack(spacing: 8) {
                    Image(systemName: "photo")
                        .font(.system(size: 32))
                        .foregroundColor(settings.themeMode.secondaryTextColor)
                    
                    if !alt.isEmpty {
                        Text(alt)
                            .font(settings.fontFamily.font(size: settings.effectiveFontSize))
                            .foregroundColor(settings.themeMode.textColor)
                    }
                    
                    Text(error)
                        .font(settings.fontFamily.font(size: settings.effectiveFontSize * 0.8))
                        .foregroundColor(.red.opacity(0.8))
                    
                    if !url.isEmpty {
                        Link(url, destination: URL(string: url) ?? URL(string: "about:blank")!)
                            .font(settings.fontFamily.font(size: settings.effectiveFontSize * 0.75))
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(settings.themeMode.codeBackground)
                .cornerRadius(8)
            }
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            loadImage()
        }
        .onChange(of: url) { _ in
            loadImage()
        }
    }
    
    private func loadImage() {
        isLoading = true
        loadError = nil
        loadedImage = nil
        
        // Handle local file paths
        let expandedPath = (url as NSString).expandingTildeInPath
        let fileURL: URL?
        
        if url.hasPrefix("/") || url.hasPrefix("~") || url.hasPrefix("file://") {
            if url.hasPrefix("file://") {
                fileURL = URL(string: url)
            } else {
                fileURL = URL(fileURLWithPath: expandedPath)
            }
        } else if let remoteURL = URL(string: url), remoteURL.scheme == "http" || remoteURL.scheme == "https" {
            // Remote URL
            loadRemoteImage(from: remoteURL)
            return
        } else {
            // Might be a relative path - try as-is
            fileURL = URL(fileURLWithPath: url)
        }
        
        if let fileURL = fileURL {
            loadLocalImage(from: fileURL)
        } else {
            isLoading = false
            loadError = "Invalid URL"
        }
    }
    
    private func loadLocalImage(from url: URL) {
        DispatchQueue.global(qos: .userInitiated).async {
            if FileManager.default.fileExists(atPath: url.path) {
                if let image = NSImage(contentsOf: url) {
                    DispatchQueue.main.async {
                        self.loadedImage = image
                        self.isLoading = false
                    }
                } else {
                    DispatchQueue.main.async {
                        self.loadError = "Could not decode image"
                        self.isLoading = false
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.loadError = "File not found"
                    self.isLoading = false
                }
            }
        }
    }
    
    private func loadRemoteImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.loadError = error.localizedDescription
                    self.isLoading = false
                    return
                }
                
                guard let data = data, let image = NSImage(data: data) else {
                    self.loadError = "Could not decode image"
                    self.isLoading = false
                    return
                }
                
                self.loadedImage = image
                self.isLoading = false
            }
        }.resume()
    }
}

// MARK: - Footnote Definition View

struct FootnoteDefinitionView: View {
    let id: String
    let content: String
    @ObservedObject var settings: ViewSettings
    let footnotes: [String: String]
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("[\(id)]")
                .font(settings.fontFamily.font(size: settings.effectiveFontSize * 0.85, weight: .medium))
                .foregroundColor(.accentColor)
            
            Text(MarkdownParser.parseInlineContent(content, settings: settings, footnotes: footnotes))
                .font(settings.fontFamily.font(size: settings.effectiveFontSize * 0.9))
                .foregroundColor(settings.themeMode.secondaryTextColor)
                .textSelection(.enabled)
        }
        .padding(.leading, 16)
        .padding(.vertical, 4)
    }
}

// MARK: - Math View

struct MathView: View {
    let content: String
    let isBlock: Bool
    @ObservedObject var settings: ViewSettings
    
    var body: some View {
        let rendered = MathRenderer.render(content, isBlock: isBlock, settings: settings)
        
        if isBlock {
            HStack {
                Spacer()
                Text(rendered)
                    .textSelection(.enabled)
                    .padding(.vertical, 12)
                Spacer()
            }
            .background(settings.themeMode.codeBackground.opacity(0.5))
            .cornerRadius(6)
        } else {
            Text(rendered)
                .textSelection(.enabled)
        }
    }
}
