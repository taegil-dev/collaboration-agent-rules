#!/usr/bin/env bash
set -euo pipefail

owner="${COLLABORATION_RULES_OWNER:-taegil-dev}"
ref="${COLLABORATION_RULES_REF:-main}"
target=.; force=0; positional=0

while (($#)); do
    case "$1" in
    --force|-f) force=1;;
    --owner) owner="${2:?Missing owner}"; shift;;
    --ref) ref="${2:?Missing ref}"; shift;;
    --help|-h) echo 'Usage: install.sh [target] [--force] [--owner OWNER] [--ref BRANCH_OR_TAG_OR_SHA]'; exit 0;;
    -*) echo "Unknown option: $1" >&2; exit 1;;
    *) ((positional == 0)) || exit 1; target="$1"; positional=1;;
    esac
    shift
done

if [[ ! -d "$target" ]]; then
    echo "Target directory does not exist: $target" >&2
    exit 1
fi

target="$(cd -- "$target" && pwd -P)"

[[ "$owner" != USERNAME && "$owner" =~ ^[A-Za-z0-9-]+$ ]] || { echo 'Set GitHub owner in the script or use --owner OWNER.' >&2; exit 1; }
[[ "$ref" =~ ^[A-Za-z0-9._/-]+$ && "$ref" != *..* ]] || { echo 'Invalid ref.' >&2; exit 1; }

for cmd in curl unzip; do command -v "$cmd" >/dev/null || { echo "Missing command: $cmd" >&2; exit 1; }; done

tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
curl -fSL --retry 2 "https://github.com/$owner/collaboration-agent-rules/archive/$ref.zip" -o "$tmp/rules.zip"
unzip -q "$tmp/rules.zip" -d "$tmp/extracted"

roots=("$tmp/extracted"/*)
[[ ${#roots[@]} -eq 1 && -d "${roots[0]}" ]] || { echo 'Unexpected archive layout.' >&2; exit 1; }

source_dir="${roots[0]}"
[[ -z "$(find "$source_dir" -type l -print -quit)" ]] || { echo 'Archive contains symlinks.' >&2; exit 1; }
[[ -f "$source_dir/AGENTS.md" && -f "$source_dir/CLAUDE.md" && -d "$source_dir/.agents" ]] || { echo 'Missing source rules.' >&2; exit 1; }

installed=0; skipped=0; backed=0; backup=''
install_file() {
    local rel="$1" src="$source_dir/$1" dst="$target/$1" part cur="$target"
    IFS=/ read -ra parts <<< "$rel"

    for part in "${parts[@]}"; do cur="$cur/$part"; [[ ! -L "$cur" ]] || { echo "Unsafe symlink: $cur" >&2; exit 1; }; done

    if [[ -e "$dst" ]]; then
        [[ -f "$dst" ]] || { echo "Not a regular file: $dst" >&2; exit 1; }
        
        if cmp -s "$src" "$dst" || (( ! force )) || [[ "$rel" == .agents/sessions/* || "$rel" == .agents/art/* || "$rel" == .agents/project/* ]]; then
            echo "Skipped: $rel"; skipped=$((skipped+1)); return
        fi
        if [[ -z "$backup" ]]; then backup="$(mktemp -d "$target/.agent-rules-backup.XXXXXXXX")"; fi
        mkdir -p -- "$backup/$(dirname -- "$rel")"
        cp -p -- "$dst" "$backup/$rel"; backed=$((backed+1))
    fi

    mkdir -p -- "$(dirname -- "$dst")"
    cp -- "$src" "$dst"; installed=$((installed+1)); echo "Installed: $rel"
}

install_file AGENTS.md
install_file CLAUDE.md

while IFS= read -r -d '' file; do
    rel="${file#"$source_dir/"}"
    case "$rel" in .agents/sessions/.gitignore) ;; .agents/sessions/*|.agents/cache/*|.agents/logs/*|.agents/tmp/*) continue;; esac
    install_file "$rel"
done < <(find "$source_dir/.agents" -type f -print0)

printf '\nTarget: %s\nInstalled: %s | Skipped: %s | Backed up: %s\n' "$target" "$installed" "$skipped" "$backed"
[[ -z "$backup" ]] || echo "Backup: $backup"
