function __aws_complete
    env COMP_LINE=(commandline -pc) aws_completer | tr -d ' '
end

complete --command aws --no-files --arguments '(__aws_complete)'
