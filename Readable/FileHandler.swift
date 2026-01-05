import Foundation
import AppKit

class FileHandler {
    
    static let supportedExtensions = ["md", "markdown", "txt"]
    
    static func canHandle(url: URL) -> Bool {
        return supportedExtensions.contains(url.pathExtension.lowercased())
    }
    
    static func loadContent(from url: URL) throws -> String {
        return try String(contentsOf: url, encoding: .utf8)
    }
    
    static func showOpenPanel() -> URL? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [
            .init(filenameExtension: "md")!,
            .init(filenameExtension: "markdown")!,
            .plainText
        ]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.title = "Open Markdown File"
        panel.prompt = "Open"
        
        if panel.runModal() == .OK {
            return panel.url
        }
        return nil
    }
}
