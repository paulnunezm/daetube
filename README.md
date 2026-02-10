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
swift daetube.swift
```

Copy a YouTube URL; it should launch `mpv`.

## Compile (binary)

Example install path: `~/Applications/DaeTube/DaeTube`.

```sh
mkdir -p ~/Applications/DaeTube
swiftc /Users/.../.../DaeTube/DaeTube.swift -O -o ~/Applications/DaeTube/daetube
```

## Run as a user agent (LaunchAgent)

Create this file:

`~/Library/LaunchAgents/com.nunez.daetube.pdlist`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
  <dict>
    <key>Label</key>
    <string>com.nunez.daetube</string>

    <key>ProgramArguments</key>
    <array>
      <string>/Users/.../Applications/DaeTube/daetubee</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>StandardOutPath</key>
    <string>/Users/.../Library/Logs/daetube.log</string>
    <key>StandardErrorPath</key>
    <string>/Users/.../Library/Logs/daetube.log</string>
  </dict>
</plist>
```

Load the agent:

```sh
launchctl unload ~/Library/LaunchAgents/com.nunez.daetube.plist 2>/dev/null
launchctl load ~/Library/LaunchAgents/com.nunez.daetube.plist
```

Check status and logs:

```sh
launchctl list | grep daetube
tail -n 100 ~/Library/Logs/daetube.log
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
