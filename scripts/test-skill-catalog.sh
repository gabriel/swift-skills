#!/bin/sh
# Exercise the installed helper against a local main branch, without GitHub.
set -eu

helper="$(dirname "$0")/../skills/swift-skills/scripts/catalog.sh"
tmp=$(mktemp -d)
trap 'rm -r "$tmp" </dev/null' EXIT
unset GIT_DIR GIT_WORK_TREE GIT_COMMON_DIR GIT_INDEX_FILE GIT_OBJECT_DIRECTORY
export HOME="$tmp" XDG_CACHE_HOME="$tmp/cache with spaces"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL="$tmp/.gitconfig" GIT_ALLOW_PROTOCOL=file
repo="$tmp/upstream"
git init --quiet --initial-branch=main "$repo"
git config --file "$GIT_CONFIG_GLOBAL" "url.file://$repo.insteadOf" https://github.com/gabriel/swift-skills.git

add_guide() {
    mkdir -p "$repo/skills/$1"
    printf '%s\n' '---' "name: $1" "description: $2" '---' 'Guide body' > "$repo/skills/$1/SKILL.md"
    git -C "$repo" add skills
    git -C "$repo" -c user.name=Test -c user.email=test@example.com commit -qm "$2"
}

add_guide swift-skills 'Entry point'
add_guide first 'Original guide'
first=$(git -C "$repo" rev-parse HEAD)
sh "$helper" > "$tmp/catalog"
grep -Fxq "Commit: $first" "$tmp/catalog"
grep -Fxq 'description: Original guide' "$tmp/catalog"
if grep -Eq 'Entry point|Guide body' "$tmp/catalog"; then exit 1; fi

add_guide first 'Updated guide'
add_guide second 'New guide'
latest=$(git -C "$repo" rev-parse HEAD)
sh "$helper" > "$tmp/other" &
other=$!
sh "$helper" > "$tmp/catalog"
wait "$other"
cmp "$tmp/catalog" "$tmp/other"
grep -Fxq 'Source: main' "$tmp/catalog"
grep -Fxq "Commit: $latest" "$tmp/catalog"
grep -Fxq 'description: Updated guide' "$tmp/catalog"
grep -Fxq 'description: New guide' "$tmp/catalog"
cache=$(sed -n 's/^Cache: //p' "$tmp/catalog")
git --git-dir="$cache" show "${first}:skills/first/SKILL.md" | grep -Fxq 'description: Original guide'

mv "$repo" "$tmp/offline"
sh "$helper" > "$tmp/cached" 2> "$tmp/fetch-error"
grep -q '^Source: cached' "$tmp/cached"
grep -Fxq "Commit: $latest" "$tmp/cached"
if XDG_CACHE_HOME="$tmp/empty" sh "$helper" > /dev/null 2>&1; then exit 1; fi
echo "Skill discovery, parallel refresh and offline fallback passed."
