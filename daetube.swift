import AppKit
import Foundation

final class ClipboardMonitor {
    private let pasteboard: NSPasteboard
    private var lastChangeCount: Int
    private var lastString: String?
    private var lastLaunchedURL: String?

    init(pasteboard: NSPasteboard = .general) {
        self.pasteboard = pasteboard
        self.lastChangeCount = pasteboard.changeCount
        self.lastString = pasteboard.string(forType: .string)
        self.lastLaunchedURL = nil
    }

    func start(pollInterval: TimeInterval = 0.5) {
        print("Listening for clipboard changes. Press Ctrl+C to stop.")

        prewarmYtDlp()

        Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in
            self?.checkForChanges()
        }
    }

    private func prewarmYtDlp() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = [
            "yt-dlp",
            "--cookies-from-browser",
            "chrome",
            "--skip-download",
            "--no-playlist",
            "https://www.youtube.com/watch?v=dQw4w9WgXcQ"
        ]
        process.standardOutput = nil
        process.standardError = nil
        do {
            try process.run()
        } catch {
            print("Prewarm failed: \(error)")
        }
    }

    private func checkForChanges() {
        let changeCount = pasteboard.changeCount
        guard changeCount != lastChangeCount else {
            return
        }

        print("on Clipboard change")

        lastChangeCount = changeCount

        if let newString = pasteboard.string(forType: .string) {
            if newString != lastString {
                lastString = newString
                handleClipboardText(newString)
            }
        } else {
            lastString = nil
            print("Clipboard changed")
        }
    }

    private func handleClipboardText(_ text: String) {
        if let url = firstYouTubeURL(in: text) {
            if url != lastLaunchedURL {
                lastLaunchedURL = url
                launchMPV(with: url)
            }
            return
        }

        print("Clipboard changed")
    }

    private func firstYouTubeURL(in text: String) -> String? {
        let pattern = #"https?://(?:www\.)?(?:youtu\.be/\S+|youtube\.com/\S+|m\.youtube\.com/\S+|music\.youtube\.com/\S+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: range) else {
            return nil
        }
        guard let matchRange = Range(match.range, in: text) else {
            return nil
        }
        return String(text[matchRange])
    }

    private func launchMPV(with url: String) {
        print("Launching mpv: \(url)")
        let process = Process()
        // Use /usr/bin/env to resolve mpv from PATH.
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = [
            "mpv",
            "--ytdl-raw-options=cookies-from-browser=chrome",
            "\(url)"
        ]
        do {
            try process.run()
        } catch {
            print("Failed to launch mpv. Is it installed? Error: \(error)")
        }
    }
}

let monitor = ClipboardMonitor()
monitor.start()
RunLoop.main.run()
