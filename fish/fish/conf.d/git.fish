if status is-interactive
    if command -q git
        abbr --add gs git status
        abbr --add ga git add
        abbr --add gc --set-cursor 'git commit -m "%"'
        abbr --add gco git checkout
        abbr --add gd git diff
        abbr --add gfp "git fetch; and git pull"
        abbr --add gp git push
    end
end
