#!/bin/sh
# Refresh the guides without checking out files or touching the caller's repo.
set -eu

url=https://github.com/gabriel/swift-skills.git
cache=${XDG_CACHE_HOME:-"$HOME/.cache"}/gabriel/swift-skills.git
ref=refs/remotes/origin/main
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY

swift_skills_git() {
    git --git-dir="$cache" "$@"
}

# Concurrent agents share Git's shallow history and refs. Serialize updates
# with the system lock utility, which releases the lock even on interruption.
mkdir -p "${cache%/*}"
exec 9>>"$cache.lock"
if command -v flock >/dev/null; then
    flock -w 30 9
elif command -v lockf >/dev/null; then
    lockf -t 30 9
fi

if [ ! -e "$cache" ]; then
    git init --quiet --bare "$cache"
elif [ "$(swift_skills_git rev-parse --is-bare-repository)" != true ]; then
    echo "Expected a bare Git cache at $cache" >&2
    exit 1
fi

source=main
if ! GIT_TERMINAL_PROMPT=0 swift_skills_git fetch --quiet --depth=1 --no-tags \
    --no-recurse-submodules "$url" "+refs/heads/main:$ref"; then
    source="cached (refresh failed, may be stale)"
fi
if ! commit=$(swift_skills_git rev-parse --verify --quiet "$ref^{commit}"); then
    echo "No cached swift-skills commit available." >&2
    exit 1
fi
exec 9>&-

printf 'Source: %s\nCache: %s\nCommit: %s\n' "$source" "$cache" "$commit"
files=$(swift_skills_git ls-tree -r --name-only "$commit" -- skills)
printf '%s\n' "$files" |
    awk -F/ 'NF == 3 && $2 != "swift-skills" && $3 == "SKILL.md"' |
    while IFS= read -r path; do
        printf '\n%s\n' "$path"
        swift_skills_git show "$commit:$path" | sed -n '1{ /^---$/!q; }; 1,/^---$/p'
    done
