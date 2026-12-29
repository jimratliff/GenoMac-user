#!/usr/bin/env zsh

function set_notfinder_settings() {
  # Set NotFinder settings that are enforced every time Hypervisor runs.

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

  report_end_phase_standard

}
