function webloc-create --argument-names filename url
    guard-darwin; or return 1

    if test -z "$filename" || test -z "$url"
        echo "[ERROR] usage: url-fish-create <filename> <url>" >&2
        return 1
    end

    echo '<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
    <dict>
        <key>URL</key>
        <string>'$url'</string>
    </dict>
</plist>' > "$filename.webloc"
end
