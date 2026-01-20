# PERFECTED

function electron-apps
    # Check if running on macOS
    if not test (uname) = Darwin
        echo "Error: This function only works on macOS" >&2
        return 1
    end

    # get the latest electron version
    set latest_ver (npm view electron version)
    set latest_major (string split '.' $latest_ver)[1]

    mdfind kind:app 2>/dev/null | sort -u | while read -l app
        set filename "$app/Contents/Frameworks/Electron Framework.framework/Electron Framework"
        if not test -f $filename
            continue
        end

        # grep 'Chrome', ignore case 'Electron', no '%s', get 3rd item delimited by '/'
        set app_ver (strings "$filename" | grep "Chrome/" | grep -i Electron | grep -v '%s' | sort -u | cut -d '/' -f 3)
        set app_major (string split '.' $app_ver)[1]
        set app_name (string split '/' $app)[-1]
        set color (test $app_major -lt $latest_major; and echo red; or echo green)
        echo "App Name:          "(set_color $color)$app_name(set_color normal)
        echo "Electron Version:  $app_ver"
        echo "File Name:         $filename"
        echo
    end
end
