#!/usr/bin/env zsh

function set_notfinder_settings() {
  # Set NotFinder settings that are enforced every time Hypervisor runs.

  # Quit NotFinder if running, and relaunch at end if it had been running
  local NotFinder_is_running=false
  if app_is_running "$BUNDLE_ID_NOTFINDER"; then
    NotFinder_is_running=true
  fi
  quit_app_by_bundle_id_if_running "$BUNDLE_ID_NOTFINDER"

  report_start_phase_standard
  report_action_taken "Adjust settings for NotFinder"

  local prefs_file="${NOTFINDER_PREFS_DIRECTORY}/prefs.json"

  # Explorer settings
  report_adjust_setting "Omit the “..” at top of list view that takes you to parent"
  jsonpref write "$prefs_file" --dict "explorer" "show_parent_row" false

  report_adjust_setting "Double-click to open folders (Single-click only selects, as in Finder)"
  jsonpref write "$prefs_file" --dict "explorer" "double_click_opens_folders" true

  # Listing settings
  report_adjust_setting "Listings: Alternate row colors"
  jsonpref write "$prefs_file" --dict "listing" "alternate_row_colors" true

  report_adjust_setting "Listings: Fit column widths"
  jsonpref write "$prefs_file" --dict "listing" "fit_column_widths" true

  # Inspector settings
  report_adjust_setting "Inspector: Show focused item’s details (kind, size, dimensions, signature)"
  jsonpref write "$prefs_file" --dict "inspector" "information" true

  # Sidebar settings
  report_adjust_setting "sidebar: Set number of recent folders to display"
  jsonpref write "$prefs_file" --dict "sidebar" "recent_folders" 5

  # Hide selected standard folders in sidebar

  report_adjust_setting "Sidebar: Hide selected standard folders in Favorites"

  jsonpref write "$prefs_file" --dict "sidebar" "hidden_favorites" '[
    "applications",
    "desktop",
    "disk-usage",
    "documents",
    "downloads",
    "movies",
    "music",
    "pictures",
    "trash"
  ]'

  # Adopt theme.json
  replace_config_file \
    --source "${NOTFINDER_RESOURCE_DIRECTORY}/theme.json" \
    --destination "${NOTFINDER_PREFS_DIRECTORY}/theme.json" \
    --validate-json

  if [[ $NotFinder_is_running == true ]]; then
    launch_app_by_bundle_id_in_background_hidden "$BUNDLE_ID_NOTFINDER"
  fi

  report_end_phase_standard

}

function conditionally_set_user_notfinder_sidebar_favorites() {
  # Conditionally sets NotFinder’s sidebar Favorites (from Finder’s sidebar Favorites).
  report_start_phase_standard

  # If regular Finder’s sidebar Favorites haven’t been set, we’ll defer setting NotFinder’s because
  # this may be because the user is waiting until certain cloud-storage folders have synced or
  if ! test_genomac_user_state "$PERM_FINDER_SIDEBAR_HAS_BEEN_ARRANGED_FOR_NONBAREBONES_USER"; then
    report_to_log "Skipping setting NotFinder sidebar Favorites, because this hasn’t been done for regular Finder."
    report_end_phase_standard
    return 0
  fi

  run_if_user_has_not_done \
    "$PERM_NOTFINDER_SIDEBAR_HAS_BEEN_ARRANGED" \
    create_NotFinder_bookmarks_from_Finder_sidebar_Favorites \
    report_to_log "Skipping setting NotFinder sidebar Favorites, because this was done in the past."

  report_end_phase_standard
}

function create_NotFinder_bookmarks_from_Finder_sidebar_Favorites() {
  # Create bookmarks.json for NotFinder from user’s finder_sidebar_favorites_name_path_pairs.jsonl
  report_start_phase_standard

  local file_to_read="$USER_SPECIFIC_FINDER_SIDEBAR_FAVORITES_FILE"

  # Requires existence of user-specific sidebar specifications
  # Note: This is in contrast to how regular Finder handles this: If not user-specific Favorites are provided,
  #       a default set is used. For now, while my usage of NotFinder is still TBD, this seems too fussy.
  #       If I later want to conform NotFinder’s appropach to Finders, I should unify the code in this respect.
  local REPLY
  check_file_exists_and_is_readable "$file_to_read"
  if (( REPLY == 0 )); then
    report_action_taken "Skipping setting NotFinder sidebar Favorites, because no user-specific specification file was found at “${file_to_read}”."
    report_end_phase_standard
    return 0
  fi

  report_action_taken "Creating NotFinder bookmarks at “${destination}”."

  local destination="${NOTFINDER_PREFS_DIRECTORY}/bookmarks.json"
  local temporary_file
  mkdir -p "$NOTFINDER_PREFS_DIRECTORY"
  temporary_file=$(mktemp "${destination}.XXXXXX")

  # Convert Finder’s [nickname, path] pairs, then publish the complete file at once.
  if ! jq -Rn '
      {paths: [
        inputs
        | select(test("^[[:space:]]*(#|$)") | not)
        | fromjson
        | {path: .[1], name: .[0]}
      ]}
    ' < "$file_to_read" > "$temporary_file" ||
      ! mv -f "$temporary_file" "$destination"; then
    rm -f "$temporary_file"
    return 1
  fi

  report_end_phase_standard
}
