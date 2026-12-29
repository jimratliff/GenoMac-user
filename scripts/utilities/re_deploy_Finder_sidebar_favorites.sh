#!/usr/bin/env zsh

# Fail early on unset variables or command failure
set -euo pipefail

source "${HOME}/.genomac-user/scripts/0_initialize_me_first.sh"

safe_source "${GMU_SETTINGS_SCRIPTS}/set_finder_sidebar_favorites.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_notfinder_settings.sh"

function main() {
  report_action_taken "Refreshing Finder’s sidebar Favorites (ONLY when there’s a user-specific specification in Dropbox)"
  set_user_finder_sidebar_favorites

  report_action_taken "Refreshing NotFinder’s sidebar Favorites (ONLY when there’s a user-specific specification in Dropbox)"
  create_NotFinder_bookmarks_from_Finder_sidebar_Favorites
}

main
