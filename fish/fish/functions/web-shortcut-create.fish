function web-shortcut-create --argument-names filename url
    guard-darwin; or return 1

    if test -z "$filename" || test -z "$url"
        echo "[ERROR] usage: url-fish-create <filename> <url>" >&2
        return 1
    end

    echo '<!doctype html>
<meta http-equiv="refresh" content="0; url='$url'">' > "$filename.html"
end
