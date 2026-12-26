#!/usr/bin/env zsh

# Compare an app's preference files before and after a manual settings change.
# Alternatively, export DETECTIVE_PREFS_DIR and omit the path.
# Usage: detective-prefs.sh "$HOME/Library/Application Support/My App"
set -euo pipefail

prefs_dir=${1-${DETECTIVE_PREFS_DIR:-}}
if (( $# > 1 )) || [[ ! -d "$prefs_dir" ]]; then
	print -u2 -r -- "Usage: ${0:t} [directory] (defaults to DETECTIVE_PREFS_DIR)"
	exit 2
fi

prefs_dir=${prefs_dir:A}
print -r -- "Watching $prefs_dir"
results_root=${GMU_LOCAL_DEFAULTS_DETECTIVE_RESULTS:-$HOME/genomac-detective}
results_root=${results_root:A}

# Never copy snapshots into themselves.
if [[ "$results_root/" == "${prefs_dir%/}/"* ]]; then
	print -u2 -- "Choose a directory that doesn't contain the results folder."
	exit 2
fi

# Preferences may contain secrets. Keep each run private and available for review.
umask 077
mkdir -p "$results_root"
results_dir=$(mktemp -d "$results_root/prefs-$(date +%Y%m%d-%H%M%S).XXXXXX")
print -r -- "Saving snapshots in $results_dir"

function checkpoint() {
	# Include hidden files and subdirectories. Copy symbolic links as links.
	rsync -rl -- "$prefs_dir/" "$results_dir/$1/"
}

checkpoint before
print -r -- "Change the app settings, then press Return once the app has saved them."
read -r unused
checkpoint after

cd "$results_dir"

# Format only disposable copies. Sorted keys suppress object reordering noise.
if (( $+commands[jq] )); then
	comparison_dir=$(mktemp -d "$results_dir/comparison.XXXXXX")
	trap 'rm -rf -- "$comparison_dir"' EXIT
	cp -R before after "$comparison_dir/"
	cd "$comparison_dir"
	for file in {before,after}/**/*.[jJ][sS][oO][nN](ND.); do
		# Keep malformed or empty JSON verbatim.
		if jq -S -s 'if length == 1 then .[0] else error("expected one JSON value") end' \
			"$file" > formatted 2>/dev/null; then
			mv -f formatted "$file"
		else
			print -u2 -r -- "Comparing unformatted file: $file"
		fi
	done
else
	print -u2 -- "jq unavailable. Comparing original files."
fi

# Disable rename detection so every new file appears as an addition.
if git --no-pager diff --no-index --no-renames --color=auto -- before after; then
	print -- "No differences found in the compared files."
else
	# Git returns 1 for differences. Propagate actual errors.
	result=$?
	(( result == 1 )) || exit "$result"
fi
