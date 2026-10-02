if status is-interactive
    if command -q yt-dlp
        abbr --add dlv "yt-dlp -o"
        abbr --add dlvc "yt-dlp --cookies-from-browser brave -o"
    end
end
