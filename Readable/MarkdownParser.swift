import Foundation
import SwiftUI
import AppKit

// MARK: - Parsed Block Types

enum MarkdownBlock {
    case heading(level: Int, content: String)
    case paragraph(content: String)
    case codeBlock(language: String?, code: String)
    case blockquote(content: String)
    case unorderedList(items: [ListItem])
    case orderedList(items: [ListItem])
    case table(headers: [String], alignments: [TableAlignment], rows: [[String]])
    case horizontalRule
    case image(alt: String, url: String)
    case footnoteDefinition(id: String, content: String)
    case math(content: String, isBlock: Bool)
}

struct ListItem {
    let content: String
    let isChecked: Bool?
}

// MARK: - Syntax Highlighting

struct SyntaxHighlighter {
    
    static let keywords: Set<String> = [
        "func", "var", "let", "if", "else", "for", "while", "return", "import", "class", "struct",
        "enum", "switch", "case", "break", "continue", "default", "do", "try", "catch", "throw",
        "throws", "async", "await", "public", "private", "static", "final", "override", "init",
        "self", "super", "nil", "null", "true", "false", "guard", "defer", "where", "in",
        "def", "from", "as", "with", "lambda", "yield", "pass", "raise", "except", "finally",
        "global", "nonlocal", "assert", "del", "elif", "is", "not", "and", "or", "None", "True", "False",
        "function", "const", "new", "this", "typeof", "instanceof", "undefined", "void",
        "export", "extends", "implements", "interface", "type", "namespace", "declare",
        "fn", "mut", "impl", "trait", "pub", "mod", "use", "crate", "match", "loop", "move",
        "package", "go", "chan", "select", "range", "fallthrough", "goto"
    ]
    
    static let types: Set<String> = [
        "String", "Int", "Float", "Double", "Bool", "Array", "Dictionary", "Set", "Optional",
        "Any", "AnyObject", "Void", "Never", "Error", "Result", "some",
        "int", "float", "double", "char", "bool", "void", "long", "short", "byte",
        "str", "list", "dict", "tuple", "set", "object", "bytes",
        "number", "string", "boolean", "any", "unknown", "never",
        "i32", "i64", "u32", "u64", "f32", "f64", "usize", "isize"
    ]
    
    static func highlight(_ code: String, language: String?, settings: ViewSettings) -> AttributedString {
        var result = AttributedString()
        let lines = code.components(separatedBy: "\n")
        let fontSize = settings.effectiveFontSize * 0.9
        
        let baseColor: Color = settings.themeMode == .dark ? Color(white: 0.85) : Color(white: 0.2)
        let keywordColor: Color = settings.themeMode == .dark ? Color(red: 0.8, green: 0.4, blue: 0.8) : Color(red: 0.6, green: 0.1, blue: 0.6)
        let typeColor: Color = settings.themeMode == .dark ? Color(red: 0.4, green: 0.7, blue: 0.9) : Color(red: 0.1, green: 0.4, blue: 0.7)
        let stringColor: Color = settings.themeMode == .dark ? Color(red: 0.9, green: 0.6, blue: 0.5) : Color(red: 0.7, green: 0.2, blue: 0.1)
        let commentColor: Color = settings.themeMode == .dark ? Color(white: 0.5) : Color(white: 0.45)
        let numberColor: Color = settings.themeMode == .dark ? Color(red: 0.7, green: 0.85, blue: 0.6) : Color(red: 0.2, green: 0.5, blue: 0.2)
        
        for (lineIndex, line) in lines.enumerated() {
            var lineResult = AttributedString()
            var i = line.startIndex
            
            while i < line.endIndex {
                let remaining = String(line[i...])
                
                // Comments
                if remaining.hasPrefix("//") || remaining.hasPrefix("#") {
                    var comment = AttributedString(remaining)
                    comment.font = .system(size: fontSize, design: .monospaced)
                    comment.foregroundColor = commentColor
                    lineResult.append(comment)
                    break
                }
                
                // Strings (double quotes)
                if remaining.hasPrefix("\"") {
                    var stringEnd = remaining.index(after: remaining.startIndex)
                    var escaped = false
                    while stringEnd < remaining.endIndex {
                        let char = remaining[stringEnd]
                        if escaped {
                            escaped = false
                        } else if char == "\\" {
                            escaped = true
                        } else if char == "\"" {
                            stringEnd = remaining.index(after: stringEnd)
                            break
                        }
                        stringEnd = remaining.index(after: stringEnd)
                    }
                    let stringText = String(remaining[..<stringEnd])
                    var str = AttributedString(stringText)
                    str.font = .system(size: fontSize, design: .monospaced)
                    str.foregroundColor = stringColor
                    lineResult.append(str)
                    i = line.index(i, offsetBy: stringText.count)
                    continue
                }
                
                // Strings (single quotes)
                if remaining.hasPrefix("'") {
                    var stringEnd = remaining.index(after: remaining.startIndex)
                    var escaped = false
                    while stringEnd < remaining.endIndex {
                        let char = remaining[stringEnd]
                        if escaped {
                            escaped = false
                        } else if char == "\\" {
                            escaped = true
                        } else if char == "'" {
                            stringEnd = remaining.index(after: stringEnd)
                            break
                        }
                        stringEnd = remaining.index(after: stringEnd)
                    }
                    let stringText = String(remaining[..<stringEnd])
                    var str = AttributedString(stringText)
                    str.font = .system(size: fontSize, design: .monospaced)
                    str.foregroundColor = stringColor
                    lineResult.append(str)
                    i = line.index(i, offsetBy: stringText.count)
                    continue
                }
                
                // Numbers
                if let match = remaining.range(of: #"^[0-9]+\.?[0-9]*"#, options: .regularExpression) {
                    let numText = String(remaining[match])
                    var num = AttributedString(numText)
                    num.font = .system(size: fontSize, design: .monospaced)
                    num.foregroundColor = numberColor
                    lineResult.append(num)
                    i = line.index(i, offsetBy: numText.count)
                    continue
                }
                
                // Words
                if let match = remaining.range(of: #"^[a-zA-Z_][a-zA-Z0-9_]*"#, options: .regularExpression) {
                    let word = String(remaining[match])
                    var wordAttr = AttributedString(word)
                    wordAttr.font = .system(size: fontSize, design: .monospaced)
                    
                    if keywords.contains(word) {
                        wordAttr.foregroundColor = keywordColor
                    } else if types.contains(word) {
                        wordAttr.foregroundColor = typeColor
                    } else {
                        wordAttr.foregroundColor = baseColor
                    }
                    
                    lineResult.append(wordAttr)
                    i = line.index(i, offsetBy: word.count)
                    continue
                }
                
                // Other characters
                var char = AttributedString(String(line[i]))
                char.font = .system(size: fontSize, design: .monospaced)
                char.foregroundColor = baseColor
                lineResult.append(char)
                i = line.index(after: i)
            }
            
            result.append(lineResult)
            if lineIndex < lines.count - 1 {
                result.append(AttributedString("\n"))
            }
        }
        
        return result
    }
}

// MARK: - Math Renderer

struct MathRenderer {
    
    static func render(_ latex: String, isBlock: Bool, settings: ViewSettings) -> AttributedString {
        var result = latex
        
        // Greek letters
        let greekMap: [String: String] = [
            "\\alpha": "α", "\\beta": "β", "\\gamma": "γ", "\\delta": "δ",
            "\\epsilon": "ε", "\\zeta": "ζ", "\\eta": "η", "\\theta": "θ",
            "\\iota": "ι", "\\kappa": "κ", "\\lambda": "λ", "\\mu": "μ",
            "\\nu": "ν", "\\xi": "ξ", "\\pi": "π", "\\rho": "ρ",
            "\\sigma": "σ", "\\tau": "τ", "\\upsilon": "υ", "\\phi": "φ",
            "\\chi": "χ", "\\psi": "ψ", "\\omega": "ω",
            "\\Gamma": "Γ", "\\Delta": "Δ", "\\Theta": "Θ", "\\Lambda": "Λ",
            "\\Xi": "Ξ", "\\Pi": "Π", "\\Sigma": "Σ", "\\Phi": "Φ",
            "\\Psi": "Ψ", "\\Omega": "Ω"
        ]
        
        // Math symbols
        let symbolMap: [String: String] = [
            "\\infty": "∞", "\\partial": "∂", "\\nabla": "∇",
            "\\sum": "∑", "\\prod": "∏", "\\int": "∫",
            "\\sqrt": "√", "\\pm": "±", "\\mp": "∓",
            "\\times": "×", "\\div": "÷", "\\cdot": "·",
            "\\leq": "≤", "\\geq": "≥", "\\neq": "≠",
            "\\approx": "≈", "\\equiv": "≡", "\\propto": "∝",
            "\\subset": "⊂", "\\supset": "⊃", "\\subseteq": "⊆", "\\supseteq": "⊇",
            "\\in": "∈", "\\notin": "∉", "\\cup": "∪", "\\cap": "∩",
            "\\emptyset": "∅", "\\forall": "∀", "\\exists": "∃",
            "\\neg": "¬", "\\land": "∧", "\\lor": "∨",
            "\\rightarrow": "→", "\\leftarrow": "←", "\\Rightarrow": "⇒", "\\Leftarrow": "⇐",
            "\\leftrightarrow": "↔", "\\Leftrightarrow": "⇔",
            "\\therefore": "∴", "\\because": "∵",
            "\\angle": "∠", "\\degree": "°",
            "\\prime": "′", "\\ldots": "…", "\\cdots": "⋯",
            "\\langle": "⟨", "\\rangle": "⟩",
            "\\lfloor": "⌊", "\\rfloor": "⌋",
            "\\lceil": "⌈", "\\rceil": "⌉"
        ]
        
        for (latex, unicode) in greekMap {
            result = result.replacingOccurrences(of: latex, with: unicode)
        }
        for (latex, unicode) in symbolMap {
            result = result.replacingOccurrences(of: latex, with: unicode)
        }
        
        // Handle fractions
        result = result.replacingOccurrences(of: #"\\frac\{([^}]+)\}\{([^}]+)\}"#, with: "($1)/($2)", options: .regularExpression)
        
        // Clean up
        result = result.replacingOccurrences(of: #"\\[a-zA-Z]+"#, with: "", options: .regularExpression)
        result = result.replacingOccurrences(of: "{", with: "")
        result = result.replacingOccurrences(of: "}", with: "")
        result = result.replacingOccurrences(of: "^", with: "")
        result = result.replacingOccurrences(of: "_", with: "")
        
        let fontSize = settings.effectiveFontSize * (isBlock ? 1.2 : 1.0)
        var attributed = AttributedString(result)
        attributed.font = .system(size: fontSize, design: .serif)
        attributed.foregroundColor = settings.themeMode.textColor
        
        return attributed
    }
}

// MARK: - Main Parser

struct MarkdownParser {
    
    static func parseBlocks(_ markdown: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        let lines = markdown.components(separatedBy: "\n")
        var i = 0
        
        while i < lines.count {
            let line = lines[i]
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Empty line
            if trimmed.isEmpty {
                i += 1
                continue
            }
            
            // Code block
            if trimmed.hasPrefix("```") {
                let language = trimmed.count > 3 ? String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces) : nil
                var codeLines: [String] = []
                i += 1
                while i < lines.count && !lines[i].trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                    codeLines.append(lines[i])
                    i += 1
                }
                blocks.append(.codeBlock(language: language?.isEmpty == true ? nil : language, code: codeLines.joined(separator: "\n")))
                i += 1
                continue
            }
            
            // Math block
            if trimmed.hasPrefix("$$") {
                var mathLines: [String] = []
                let firstLine = String(trimmed.dropFirst(2))
                if firstLine.hasSuffix("$$") && firstLine.count > 2 {
                    blocks.append(.math(content: String(firstLine.dropLast(2)), isBlock: true))
                    i += 1
                    continue
                }
                if !firstLine.isEmpty {
                    mathLines.append(firstLine)
                }
                i += 1
                while i < lines.count {
                    let mathLine = lines[i]
                    if mathLine.trimmingCharacters(in: .whitespaces).hasSuffix("$$") {
                        let last = mathLine.trimmingCharacters(in: .whitespaces).dropLast(2)
                        if !last.isEmpty {
                            mathLines.append(String(last))
                        }
                        break
                    }
                    mathLines.append(mathLine)
                    i += 1
                }
                blocks.append(.math(content: mathLines.joined(separator: "\n"), isBlock: true))
                i += 1
                continue
            }
            
            // Table
            if trimmed.contains("|") && i + 1 < lines.count {
                let nextLine = lines[i + 1].trimmingCharacters(in: .whitespaces)
                if nextLine.contains("|") && nextLine.contains("-") {
                    var tableLines: [String] = [line]
                    i += 1
                    while i < lines.count && lines[i].contains("|") {
                        tableLines.append(lines[i])
                        i += 1
                    }
                    if let table = parseTable(tableLines) {
                        blocks.append(table)
                    }
                    continue
                }
            }
            
            // Horizontal rule
            if trimmed == "---" || trimmed == "***" || trimmed == "___" {
                blocks.append(.horizontalRule)
                i += 1
                continue
            }
            
            // Headers
            if let headerMatch = trimmed.range(of: #"^(#{1,6})\s+(.+)$"#, options: .regularExpression) {
                let matched = String(trimmed[headerMatch])
                let level = matched.prefix(while: { $0 == "#" }).count
                let content = String(matched.dropFirst(level)).trimmingCharacters(in: .whitespaces)
                blocks.append(.heading(level: level, content: content))
                i += 1
                continue
            }
            
            // Blockquote
            if trimmed.hasPrefix(">") {
                var quoteLines: [String] = []
                while i < lines.count && lines[i].trimmingCharacters(in: .whitespaces).hasPrefix(">") {
                    let quoteLine = lines[i].trimmingCharacters(in: .whitespaces)
                    quoteLines.append(String(quoteLine.dropFirst(1)).trimmingCharacters(in: .whitespaces))
                    i += 1
                }
                blocks.append(.blockquote(content: quoteLines.joined(separator: "\n")))
                continue
            }
            
            // Unordered list
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("+ ") {
                var items: [ListItem] = []
                while i < lines.count {
                    let listLine = lines[i].trimmingCharacters(in: .whitespaces)
                    if listLine.hasPrefix("- ") || listLine.hasPrefix("* ") || listLine.hasPrefix("+ ") {
                        let content = String(listLine.dropFirst(2))
                        let item = parseListItem(content)
                        items.append(item)
                        i += 1
                    } else {
                        break
                    }
                }
                blocks.append(.unorderedList(items: items))
                continue
            }
            
            // Ordered list
            if let _ = trimmed.range(of: #"^\d+\.\s+"#, options: .regularExpression) {
                var items: [ListItem] = []
                while i < lines.count {
                    let listLine = lines[i].trimmingCharacters(in: .whitespaces)
                    if let match = listLine.range(of: #"^\d+\.\s+(.+)$"#, options: .regularExpression) {
                        let content = String(listLine[match]).replacingOccurrences(of: #"^\d+\.\s+"#, with: "", options: .regularExpression)
                        let item = parseListItem(content)
                        items.append(item)
                        i += 1
                    } else {
                        break
                    }
                }
                blocks.append(.orderedList(items: items))
                continue
            }
            
            // Footnote definition
            if let match = trimmed.range(of: #"^\[\^([^\]]+)\]:\s*(.+)$"#, options: .regularExpression) {
                let matched = String(trimmed[match])
                if let idMatch = matched.range(of: #"\[\^([^\]]+)\]"#, options: .regularExpression) {
                    let id = String(matched[idMatch]).dropFirst(2).dropLast(1)
                    let content = matched.replacingOccurrences(of: #"^\[\^[^\]]+\]:\s*"#, with: "", options: .regularExpression)
                    blocks.append(.footnoteDefinition(id: String(id), content: content))
                }
                i += 1
                continue
            }
            
            // Image (standalone)
            if let match = trimmed.range(of: #"^!\[([^\]]*)\]\(([^)]+)\)$"#, options: .regularExpression) {
                let matched = String(trimmed[match])
                if let altMatch = matched.range(of: #"\[([^\]]*)\]"#, options: .regularExpression),
                   let urlMatch = matched.range(of: #"\(([^)]+)\)"#, options: .regularExpression) {
                    let alt = String(matched[altMatch]).dropFirst(1).dropLast(1)
                    let url = String(matched[urlMatch]).dropFirst(1).dropLast(1)
                    blocks.append(.image(alt: String(alt), url: String(url)))
                }
                i += 1
                continue
            }
            
            // Paragraph
            var paragraphLines: [String] = [line]
            i += 1
            while i < lines.count {
                let nextLine = lines[i]
                let nextTrimmed = nextLine.trimmingCharacters(in: .whitespaces)
                
                if nextTrimmed.isEmpty ||
                   nextTrimmed.hasPrefix("#") ||
                   nextTrimmed.hasPrefix("```") ||
                   nextTrimmed.hasPrefix(">") ||
                   nextTrimmed.hasPrefix("- ") ||
                   nextTrimmed.hasPrefix("* ") ||
                   nextTrimmed.hasPrefix("+ ") ||
                   nextTrimmed.hasPrefix("$$") ||
                   nextTrimmed == "---" ||
                   nextTrimmed == "***" ||
                   nextTrimmed == "___" ||
                   nextTrimmed.range(of: #"^\d+\.\s+"#, options: .regularExpression) != nil ||
                   (nextTrimmed.contains("|") && nextTrimmed.hasPrefix("|")) {
                    break
                }
                paragraphLines.append(nextLine)
                i += 1
            }
            blocks.append(.paragraph(content: paragraphLines.joined(separator: " ")))
        }
        
        return blocks
    }
    
    private static func parseListItem(_ content: String) -> ListItem {
        if content.hasPrefix("[ ] ") {
            return ListItem(content: String(content.dropFirst(4)), isChecked: false)
        } else if content.hasPrefix("[x] ") || content.hasPrefix("[X] ") {
            return ListItem(content: String(content.dropFirst(4)), isChecked: true)
        }
        return ListItem(content: content, isChecked: nil)
    }
    
    private static func parseTable(_ lines: [String]) -> MarkdownBlock? {
        guard lines.count >= 2 else { return nil }
        
        func parseCells(_ line: String) -> [String] {
            var cells = line.split(separator: "|", omittingEmptySubsequences: false).map { String($0).trimmingCharacters(in: .whitespaces) }
            if cells.first?.isEmpty == true { cells.removeFirst() }
            if cells.last?.isEmpty == true { cells.removeLast() }
            return cells
        }
        
        func parseAlignments(_ line: String) -> [TableAlignment] {
            let cells = parseCells(line)
            return cells.map { cell in
                let trimmed = cell.trimmingCharacters(in: .whitespaces)
                let hasLeft = trimmed.hasPrefix(":")
                let hasRight = trimmed.hasSuffix(":")
                
                if hasLeft && hasRight {
                    return .center
                } else if hasRight {
                    return .right
                } else {
                    return .left
                }
            }
        }
        
        let headers = parseCells(lines[0])
        let alignments = parseAlignments(lines[1])
        var rows: [[String]] = []
        
        for i in 2..<lines.count {
            let cells = parseCells(lines[i])
            if !cells.isEmpty {
                rows.append(cells)
            }
        }
        
        return .table(headers: headers, alignments: alignments, rows: rows)
    }
    
    static func extractFootnotes(from blocks: [MarkdownBlock]) -> [String: String] {
        var footnotes: [String: String] = [:]
        for block in blocks {
            if case .footnoteDefinition(let id, let content) = block {
                footnotes[id] = content
            }
        }
        return footnotes
    }
    
    // MARK: - Inline Content Parsing
    
    static func parseInlineContentForHeading(_ text: String, settings: ViewSettings, footnotes: [String: String], scale: CGFloat, weight: Font.Weight) -> AttributedString {
        var result = AttributedString()
        var currentIndex = text.startIndex
        let fontSize = settings.effectiveFontSize * scale
        let fontFamily = settings.fontFamily
        let textColor = settings.themeMode.textColor
        
        while currentIndex < text.endIndex {
            let remaining = String(text[currentIndex...])
            
            // Inline code in heading
            if let match = remaining.range(of: #"^`([^`]+)`"#, options: .regularExpression) {
                let matchedText = String(remaining[match])
                let innerText = String(matchedText.dropFirst(1).dropLast(1))
                var styled = AttributedString(innerText)
                styled.font = .system(size: fontSize * 0.85, design: .monospaced)
                styled.backgroundColor = settings.themeMode.codeBackground
                styled.foregroundColor = textColor
                result.append(styled)
                currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                continue
            }
            
            // Link in heading
            if let match = remaining.range(of: #"^\[([^\]]+)\]\(([^)]+)\)"#, options: .regularExpression) {
                let matchedText = String(remaining[match])
                if let textRange = matchedText.range(of: #"\[([^\]]+)\]"#, options: .regularExpression),
                   let urlRange = matchedText.range(of: #"\(([^)]+)\)"#, options: .regularExpression) {
                    let linkText = String(matchedText[textRange]).dropFirst(1).dropLast(1)
                    let urlString = String(matchedText[urlRange]).dropFirst(1).dropLast(1)
                    
                    var styled = AttributedString(String(linkText))
                    styled.font = fontFamily.font(size: fontSize, weight: weight)
                    styled.foregroundColor = .blue
                    styled.underlineStyle = .single
                    if let url = URL(string: String(urlString)) {
                        styled.link = url
                    }
                    result.append(styled)
                }
                currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                continue
            }
            
            // Regular character - use heading font
            var charAttr = AttributedString(String(text[currentIndex]))
            charAttr.font = fontFamily.font(size: fontSize, weight: weight)
            charAttr.foregroundColor = textColor
            result.append(charAttr)
            currentIndex = text.index(after: currentIndex)
        }
        
        return result
    }
    
    static func parseInlineContent(_ text: String, settings: ViewSettings, footnotes: [String: String]) -> AttributedString {
        let fontSize = settings.effectiveFontSize
        let fontFamily = settings.fontFamily
        let textColor = settings.themeMode.textColor
        let searchTerm = settings.searchHighlight.lowercased()
        
        // Fast path: no formatting markers at all
        if !text.contains("*") && !text.contains("`") && !text.contains("[") && !text.contains("~") && !text.contains("$") {
            return applySearchHighlightOptimized(text, searchTerm: searchTerm, settings: settings, isBold: false, isItalic: false)
        }
        
        var result = AttributedString()
        var currentIndex = text.startIndex
        var plainTextStart = text.startIndex
        
        // Helper to flush accumulated plain text
        func flushPlainText() {
            if plainTextStart < currentIndex {
                let plainText = String(text[plainTextStart..<currentIndex])
                let styled = applySearchHighlightOptimized(plainText, searchTerm: searchTerm, settings: settings, isBold: false, isItalic: false)
                result.append(styled)
            }
        }
        
        while currentIndex < text.endIndex {
            let char = text[currentIndex]
            
            // Quick check - only process special characters
            guard char == "*" || char == "`" || char == "[" || char == "~" || char == "$" || char == "!" else {
                currentIndex = text.index(after: currentIndex)
                continue
            }
            
            let remaining = String(text[currentIndex...])
            
            // Inline math
            if char == "$" && !remaining.hasPrefix("$") {
                if let endIndex = remaining.dropFirst().firstIndex(of: "$") {
                    flushPlainText()
                    let mathContent = String(remaining[remaining.index(after: remaining.startIndex)..<endIndex])
                    let rendered = MathRenderer.render(mathContent, isBlock: false, settings: settings)
                    result.append(rendered)
                    currentIndex = text.index(currentIndex, offsetBy: mathContent.count + 2)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Footnote reference
            if char == "[" && remaining.hasPrefix("[^") {
                if let match = remaining.range(of: #"^\[\^([^\]]+)\]"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    let id = String(matchedText.dropFirst(2).dropLast(1))
                    var footnoteRef = AttributedString("[\(id)]")
                    footnoteRef.font = fontFamily.font(size: fontSize * 0.75)
                    footnoteRef.foregroundColor = .blue
                    footnoteRef.baselineOffset = fontSize * 0.3
                    result.append(footnoteRef)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Image
            if char == "!" && remaining.hasPrefix("![") {
                if let match = remaining.range(of: #"^!\[([^\]]*)\]\(([^)]+)\)"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    var imgAttr = AttributedString("[Image]")
                    imgAttr.font = fontFamily.font(size: fontSize)
                    imgAttr.foregroundColor = .blue
                    result.append(imgAttr)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Bold + Italic (***)
            if char == "*" && remaining.hasPrefix("***") {
                if let match = remaining.range(of: #"^\*\*\*(.+?)\*\*\*"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    let innerText = String(matchedText.dropFirst(3).dropLast(3))
                    let styled = applySearchHighlightOptimized(innerText, searchTerm: searchTerm, settings: settings, isBold: true, isItalic: true)
                    result.append(styled)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Bold (**)
            if char == "*" && remaining.hasPrefix("**") && !remaining.hasPrefix("***") {
                if let match = remaining.range(of: #"^\*\*(.+?)\*\*"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    let innerText = String(matchedText.dropFirst(2).dropLast(2))
                    let styled = applySearchHighlightOptimized(innerText, searchTerm: searchTerm, settings: settings, isBold: true, isItalic: false)
                    result.append(styled)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Italic (*)
            if char == "*" && !remaining.hasPrefix("**") {
                if let match = remaining.range(of: #"^\*([^\*]+?)\*"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    let innerText = String(matchedText.dropFirst(1).dropLast(1))
                    let styled = applySearchHighlightOptimized(innerText, searchTerm: searchTerm, settings: settings, isBold: false, isItalic: true)
                    result.append(styled)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Inline code
            if char == "`" {
                if let match = remaining.range(of: #"^`([^`]+)`"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    let innerText = String(matchedText.dropFirst(1).dropLast(1))
                    var styled = AttributedString(innerText)
                    styled.font = .system(size: fontSize * 0.9, design: .monospaced)
                    styled.backgroundColor = settings.themeMode.codeBackground
                    styled.foregroundColor = textColor
                    result.append(styled)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Link
            if char == "[" && !remaining.hasPrefix("[^") {
                if let match = remaining.range(of: #"^\[([^\]]+)\]\(([^)]+)\)"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    if let textRange = matchedText.range(of: #"\[([^\]]+)\]"#, options: .regularExpression),
                       let urlRange = matchedText.range(of: #"\(([^)]+)\)"#, options: .regularExpression) {
                        let linkText = String(matchedText[textRange]).dropFirst(1).dropLast(1)
                        let urlString = String(matchedText[urlRange]).dropFirst(1).dropLast(1)
                        var styled = AttributedString(String(linkText))
                        styled.font = fontFamily.font(size: fontSize)
                        styled.foregroundColor = .blue
                        styled.underlineStyle = .single
                        if let url = URL(string: String(urlString)) {
                            styled.link = url
                        }
                        result.append(styled)
                    }
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // Strikethrough
            if char == "~" && remaining.hasPrefix("~~") {
                if let match = remaining.range(of: #"^~~(.+?)~~"#, options: .regularExpression) {
                    flushPlainText()
                    let matchedText = String(remaining[match])
                    let innerText = String(matchedText.dropFirst(2).dropLast(2))
                    var styled = AttributedString(innerText)
                    styled.font = fontFamily.font(size: fontSize)
                    styled.strikethroughStyle = .single
                    styled.foregroundColor = textColor
                    result.append(styled)
                    currentIndex = text.index(currentIndex, offsetBy: matchedText.count)
                    plainTextStart = currentIndex
                    continue
                }
            }
            
            // No match, continue
            currentIndex = text.index(after: currentIndex)
        }
        
        // Flush remaining plain text
        if plainTextStart < text.endIndex {
            let plainText = String(text[plainTextStart...])
            let styled = applySearchHighlightOptimized(plainText, searchTerm: searchTerm, settings: settings, isBold: false, isItalic: false)
            result.append(styled)
        }
        
        return result
    }
    
    // Optimized search highlight - processes chunks instead of character-by-character
    private static func applySearchHighlightOptimized(_ text: String, searchTerm: String, settings: ViewSettings, isBold: Bool, isItalic: Bool) -> AttributedString {
        let fontSize = settings.effectiveFontSize
        let fontFamily = settings.fontFamily
        let textColor = settings.themeMode.textColor
        let font = getFont(family: fontFamily, size: fontSize, bold: isBold, italic: isItalic)
        
        // No search term - return entire string with single style
        guard !searchTerm.isEmpty else {
            var styled = AttributedString(text)
            styled.font = font
            styled.foregroundColor = textColor
            return styled
        }
        
        // Find all matches first
        let lowerText = text.lowercased()
        var matches: [Range<String.Index>] = []
        var searchStart = lowerText.startIndex
        
        while let range = lowerText.range(of: searchTerm, range: searchStart..<lowerText.endIndex) {
            matches.append(range)
            searchStart = range.upperBound
        }
        
        // No matches - return entire string with single style
        guard !matches.isEmpty else {
            var styled = AttributedString(text)
            styled.font = font
            styled.foregroundColor = textColor
            return styled
        }
        
        // Build result with highlights
        var result = AttributedString()
        var lastEnd = text.startIndex
        
        for match in matches {
            // Add text before match
            if lastEnd < match.lowerBound {
                var before = AttributedString(String(text[lastEnd..<match.lowerBound]))
                before.font = font
                before.foregroundColor = textColor
                result.append(before)
            }
            
            // Add highlighted match
            var highlighted = AttributedString(String(text[match]))
            highlighted.font = font
            highlighted.foregroundColor = .black
            highlighted.backgroundColor = Color.yellow
            result.append(highlighted)
            
            lastEnd = match.upperBound
        }
        
        // Add remaining text
        if lastEnd < text.endIndex {
            var after = AttributedString(String(text[lastEnd...]))
            after.font = font
            after.foregroundColor = textColor
            result.append(after)
        }
        
        return result
    }
    
    // Keep old function name for compatibility but use optimized version
    private static func applySearchHighlight(_ text: String, searchTerm: String, settings: ViewSettings, isBold: Bool, isItalic: Bool) -> AttributedString {
        return applySearchHighlightOptimized(text, searchTerm: searchTerm, settings: settings, isBold: isBold, isItalic: isItalic)
    }
    
    private static func getFont(family: FontFamily, size: CGFloat, bold: Bool, italic: Bool) -> Font {
        var baseFont: NSFont
        
        switch family {
        case .system:
            baseFont = NSFont.systemFont(ofSize: size, weight: bold ? .bold : .regular)
        case .serif:
            if bold && italic {
                baseFont = NSFont(name: "NewYork-BoldItalic", size: size) ?? NSFont.systemFont(ofSize: size, weight: .bold)
            } else if bold {
                baseFont = NSFont(name: "NewYork-Bold", size: size) ?? NSFont.systemFont(ofSize: size, weight: .bold)
            } else if italic {
                baseFont = NSFont(name: "NewYork-Italic", size: size) ?? NSFont.systemFont(ofSize: size)
            } else {
                baseFont = NSFont(name: "NewYork-Regular", size: size) ?? NSFont.systemFont(ofSize: size)
            }
        case .mono:
            if bold && italic {
                baseFont = NSFont(name: "Menlo-BoldItalic", size: size) ?? NSFont.monospacedSystemFont(ofSize: size, weight: .bold)
            } else if bold {
                baseFont = NSFont(name: "Menlo-Bold", size: size) ?? NSFont.monospacedSystemFont(ofSize: size, weight: .bold)
            } else if italic {
                baseFont = NSFont(name: "Menlo-Italic", size: size) ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
            } else {
                baseFont = NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
            }
        }
        
        if italic && family == .system {
            let italicDescriptor = baseFont.fontDescriptor.withSymbolicTraits(.italic)
            baseFont = NSFont(descriptor: italicDescriptor, size: size) ?? baseFont
        }
        
        return Font(baseFont)
    }
}
