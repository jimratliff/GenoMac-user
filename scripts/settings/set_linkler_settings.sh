#!/usr/bin/env zsh

function conditionally_set_linkler_settings() {
  report_start_phase_standard

  run_if_user_has_not_done "$SESH_LINKLER_SETTINGS_HAVE_BEEN_SPECIFIED" \
    set_linkler_settings \
    "Skipping configuring Linkler, because it’s already been done earlier this session"

  report_end_phase_standard
}

function set_linkler_settings() {
  # Set settings for Linkler.
  report_start_phase_standard

  report_action_taken "Implementing settings for Linkler"

  local domain
  local path_user_linkler_directory

  domain="$BUNDLE_ID_LINKLER"

  # HINT: USER_SPECIFIC_LINKLER_DIRECTORY="$USER_SPECIFIC_BOOKMARKS_DIRECTORY/Linkler"
  path_user_linkler_directory="$USER_SPECIFIC_LINKLER_DIRECTORY"

  report_adjust_setting "Set user-specific directory for Linkler settings"
  defaults write "$domain" LINKLER_CONFIG_PATH -string "$path_user_linkler_directory"

  report_end_phase_standard
}
