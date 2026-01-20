function electron-apps
    # Check if running on macOS
    if not test (uname) = Darwin
        echo "Error: This function only works on macOS" >&2
        return 1
    end

    # get the latest electron version
    set latest_ver (npm view electron version)
    set latest_major (string split '.' $latest_ver)[1]

    mdfind "kind:app" 2>/dev/null | sort -u | while read -l app
        set filename "$app/Contents/Frameworks/Electron Framework.framework/Electron Framework"

        if test -f $filename
            set appname (string split '/' $app)[-1]
            set app_ver (strings "$filename" | grep "Chrome/" | grep -i Electron | grep -v '%s' | sort -u | cut -f 3 -d '/')
            set app_major (string split '.' $app_ver)[1]

            if test $app_major -lt $latest_major
                echo "App Name:          "(set_color red)$appname(set_color normal)
            else
                echo "App Name:          "(set_color green)$appname(set_color normal)
            end
            echo "Electron Version:  $app_ver"
            echo "File Name:         $filename"
            echo
        end
    end
end
