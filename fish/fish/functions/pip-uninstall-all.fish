function pip-uninstall-all
    guard-binary pip; or return 1

    set exclude_list pip-review packaging pip
    echo "EXCLUDING $exclude_list"

    pip freeze \
        | grep -v -E "^("(string join "|" $exclude_list)")==" \
        | xargs pip uninstall -y
end
