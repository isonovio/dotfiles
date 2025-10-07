function find_all_electron_apps
    # Check if running on macOS
    if not test (uname) = Darwin
        echo "Error: This function only works on macOS" >&2
        return 1
    end

    # Find all Electron apps on macOS and check their versions
    # Latest supported electron version as of october 2025
    set LATEST_SUPPORTED_VERSION 38
    set RED '\033[0;31m'
    set GREEN '\033[0;32m'
    set NC '\033[0m' # no color

    mdfind "kind:app" 2>/dev/null | sort -u | while read -l app
        set filename "$app/Contents/Frameworks/Electron Framework.framework/Electron Framework"

        if test -f $filename
            set appname (string split '/' $app)[-1]
            set electronVersion (strings "$filename" | grep "Chrome/" | grep -i Electron | grep -v '%s' | sort -u | cut -f 3 -d '/')
            set major (string split '.' $electronVersion)[1]

            if test $major -lt $LATEST_SUPPORTED_VERSION
                printf "App Name:          $RED$appname$NC\n"
            else
                printf "App Name:          $GREEN$appname$NC\n"
            end

            echo "Electron Version:  $electronVersion"
            echo -n "File Name:         $filename"
            echo -e "\n"
        end
    end
end
