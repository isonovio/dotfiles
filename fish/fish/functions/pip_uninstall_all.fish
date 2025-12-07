function pip_uninstall_all
    echo "IGNORING pip-review"
    pip freeze | grep -v pip-review | xargs pip uninstall -y
end
