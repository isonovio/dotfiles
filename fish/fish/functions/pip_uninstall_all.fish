function pip_uninstall_all
    set exclude_list pip-review packaging
    set pattern "^("(string join "|" $exclude_list)")=="

    echo "EXCLUDING $exclude_list"
    echo

    pip freeze | grep -v -E $pattern | xargs pip uninstall -y
end
