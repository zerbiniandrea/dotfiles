# Fuzzy-jump to a repo, cloning it from GitHub first if needed (~/.local/bin/repo-pick).
# Same as rp in ~/.zshrc.
function rp
    set -l out (repo-pick --actions); or return
    set -l dir $out[1]
    switch $out[2]
        case edit
            cd $dir; and $EDITOR .
        case '*'
            cd $dir
    end
end
