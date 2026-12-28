function brew-search --description "Search Homebrew's formulae and casks without Homebrew"
    guard-binary curl; or return 1
    guard-binary jq; or return 1

    test (count $argv) -gt 0; or begin
        echo "usage: brew-search <word>..." >&2
        return 1
    end

    set CACHE ~/.cache/brew-search
    set RED (set_color red)
    set NORMAL (set_color normal)

    mkdir -p $CACHE; or return 1
    __brew_list_update $CACHE/formula.json; or return 1
    __brew_list_update $CACHE/cask.json; or return 1

    set matches (__brew_list_match $CACHE/formula.json $CACHE/cask.json $argv)
    set --query matches[1]; or begin
        echo $RED"[ERROR] nothing found for: $argv"$NORMAL >&2
        return 1
    end
    printf '%s\n' $matches | column -t -s \t
end

function __brew_list_update --argument-names list
    set API https://formulae.brew.sh/api
    set YELLOW (set_color yellow)
    set NORMAL (set_color normal)

    # Homebrew sends the list only when it is newer than ours.
    curl --fail --silent --show-error --compressed --remote-time \
        --time-cond "$list" \
        --output "$list.partial" \
        $API/(path basename "$list")
    or begin
        test -e "$list"; or return 1
        echo $YELLOW"[WARN] could not update, searching the saved list"$NORMAL >&2
    end

    test -e "$list.partial"; or return 0
    mv "$list.partial" "$list"
    return

end

# Filter: every word has to appear.
# Sort: an exact name or alias -> matches in the names -> matches in the description.
function __brew_list_match --argument-names formulae casks
    jq --raw-output --null-input '
        ($ARGS.positional | map(ascii_downcase)) as $words
        | def has_words: ascii_downcase as $text | all($words[]; . as $word | $text | contains($word));
        def is_words: ascii_downcase | . == ($words | join(" ")) or . == ($words | join("-"));
        [
            inputs[]
            | select(.disabled | not)
            | (.token // .name) as $id
            | [$id, (if .token then .name[], .old_tokens[] else .aliases[], .oldnames[] end)] as $names
            | select("\($names | join(" ")) \(.desc)" | has_words)
            | {
                package: "\(if .token then "brew-cask" else "brew" end):\($id)",
                version: (.version // .versions.stable // "-" | split(",")[0]),
                desc: "\(.desc // "")\(if .deprecated then " (deprecated)" else "" end)",
                rank: (if any($names[]; is_words) then 0 elif ($names | join(" ") | has_words) then 1 else 2 end)
            }
        ]
        | sort_by(.rank, .package)[]
        | [.package, .version, .desc]
        | @tsv' "$formulae" "$casks" --args -- $argv[3..]
end
