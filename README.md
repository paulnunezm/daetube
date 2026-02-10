# Clipboard MPV Listener (macOS)

Listen for clipboard changes and launch `mpv` when a YouTube URL is copied.

## Dependencies

- macOS
- Xcode Command Line Tools (for `swift`/`swiftc`)
- `mpv`
- `yt-dlp` (used by `mpv` to play YouTube)
- Google Chrome (used for `--ytdl-raw-options=cookies-from-browser=chrome`)

Install with Homebrew:

```sh
brew install mpv yt-dlp
```

Install Xcode Command Line Tools:

```sh
xcode-select --install
```

## Run (script)

From the repo root:

```sh
swift clipboard_listener.swift
```

Copy a YouTube URL; it should launch `mpv`.

## Compile (binary)

Example install path: `~/Applications/ClipboardListener/clipboard_listener`.

```sh
mkdir -p ~/Applications/ClipboardListener
swiftc /Users/paulnunez/Documents/1.Projects/DaeTube/clipboard_listener.swift -O -o ~/Applications/ClipboardListener/clipboard_listener
```

## Run as a user agent (LaunchAgent)

Create this file:

`~/Library/LaunchAgents/com.nunez.clipboardlistener.plist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
  <dict>
    <key>Label</key>
    <string>com.nunez.clipboardlistener</string>

    <key>ProgramArguments</key>
    <array>
      <string>/Users/paulnunez/Applications/ClipboardListener/clipboard_listener</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>StandardOutPath</key>
    <string>/Users/paulnunez/Library/Logs/clipboard_listener.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/paulnunez/Library/Logs/clipboard_listener.log</string>
  </dict>
</plist>
```

Load the agent:

```sh
launchctl unload ~/Library/LaunchAgents/com.nunez.clipboardlistener.plist 2>/dev/null
launchctl load ~/Library/LaunchAgents/com.nunez.clipboardlistener.plist
```

Check status and logs:

```sh
launchctl list | grep clipboardlistener
tail -n 100 ~/Library/Logs/clipboard_listener.log
```

## Notes

- `mpv` uses `yt-dlp` under the hood. If it fails with a bot check, update `yt-dlp` and re-login to YouTube in Chrome.

```sh
brew upgrade yt-dlp
```

## Troubleshooting

- **mpv not found**: ensure `mpv` is installed and on your `PATH`.
- **YouTube bot check**: make sure you are signed in on Chrome; update `yt-dlp`.
- **No launches**: confirm the URL copied is a full `https://` YouTube URL.
