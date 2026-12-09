if status is-interactive
    if command -q ffmpeg
        abbr --add remux --set-cursor "ffmpeg -fflags +genpts+igndts -i % -map 0:v -map 0:a -c copy -movflags +faststart out.mp4"
        abbr --add audio-extract --set-cursor "ffmpeg -i % -vn -c:a copy out.m4a"
    end
end
