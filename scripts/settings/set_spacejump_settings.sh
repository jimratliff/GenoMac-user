#!/usr/bin/env zsh

function conditionally_configure_spacejump() {
  report_start_phase_standard

  if ! test_genomac_user_state "$SESH_SPACEJUMP_USER_WANTS_IT"; then
    report "Skipping configuring SpaceJump because this user doesn’t want it."
    report_end_phase_standard
    return 0
  fi

  run_if_user_has_not_done "$SESH_SPACEJUMP_BASIC_SETTINGS_HAVE_BEEN_SET" \
    set_spacejump_basic_settings \
    "Skipping basic settings for SpaceJump, because it’s already been configured this session"

  run_if_user_has_not_done "$PERM_SPACEJUMP_LICENSE_HAS_BEEN_ACTIVATED" \
    activate_spacejump_license \
    "Skipping activating SpaceJump license, because this has already been done in the past."

  run_if_user_has_not_done "$PERM_SPACEJUMP_LAUNCH_ON_LOGIN_HAS_BEEN_INTERACTIVELY_SET" \
    interactive_set_SpaceJump_to_launch_at_login \
    "Skipping specifying SpaceJump to launch at login because this has been done before."

  run_if_user_has_not_done "$PERM_SPACE_NAMES_HAVE_BEEN_RECORDED_BY_SPACEJUMP" \
    specify_Space_names_in_SpaceJump \
    "Skipping specifying Space names in SpaceJump because this has been done before"

  report_end_phase_standard
}

function set_spacejump_basic_settings() {
  # Set basic settings for SpaceJump
  # These “basic settings” do not include (a) license key or (b) names
  # for each Space
  report_start_phase_standard

  local domain="$DEFAULTS_DOMAINS_SPACEJUMP"
  local plist_path

  plist_path="$(legacy_plist_path_from_domain $domain)"
  create_empty_plist_if_missing "${plist_path}"

  report_action_taken "Implement basic settings for SpaceJump."

  quit_app_by_bundle_id_if_running "$BUNDLE_ID_SPACEJUMP"

  report_adjust_setting "Avoid onboarding"
  defaults write $domain "hasCompletedOnboarding" -bool true ; success_or_not

  report_adjust_setting "Notch hover: Turn OFF"
  defaults write $domain "notchSpacesEnabled" -bool false ; success_or_not

  report_adjust_setting "Clear shortcut for Toggle last two Spaces"
  defaults write $domain "toggleShortcut" -string 'cleared' ; success_or_not

  report_adjust_setting "Window tiling: Turn OFF"
  defaults write $domain "tiling.enabled" -bool false ; success_or_not

  report_adjust_setting "Drag to tile: Turn OFF"
  defaults write $domain "tiling.dragEnabled" -bool false ; success_or_not

  report_adjust_setting "Pick windows in the grid: Turn OFF"
  defaults write $domain "tiling.quickPickEnabled" -bool false ; success_or_not

  report_adjust_setting "Windows-tiling shortcuts: Turn OFF"
  defaults write $domain "tiling.shortcutsEnabled" -bool false ; success_or_not

  report_adjust_setting "Move window to Space via dragging: Turn OFF"
  defaults write $domain "dragToSwitchEnabled" -bool false ; success_or_not

  report_adjust_setting "Show Space bar at top of screen when in Quick Switcher: ON"
  # (When you open the Quick Switcher, a Mission Control-style bar appears at the
  #  top of the screen showing all your spaces as miniature rectangles. Navigate
  #  with arrow keys or click directly)
  defaults write $domain "showSpaceBar" -bool true ; success_or_not

  report_adjust_setting "Time tracking per Space: Turn OFF"
  defaults write $domain "usage_timeTrackingEnabled" -bool false ; success_or_not

  invalidate_preferences_cache

  report_end_phase_standard
}

function activate_spacejump_license() {
  # Activate license for SpaceJump
  report_start_phase_standard

  local domain="$DEFAULTS_DOMAINS_SPACEJUMP"
  local plist_path
  local license_key

  report_action_taken "Activate license for SpaceJump."

  quit_app_by_bundle_id_if_running "$BUNDLE_ID_SPACEJUMP"

  plist_path="$(legacy_plist_path_from_domain $domain)"
  create_empty_plist_if_missing "${plist_path}"

  local now_utc_as_type_date
  now_utc_as_type_date="$(date -u '+%Y-%m-%d %H:%M:%S +0000')"

  license_key="$(get_license_key_for_spacejump)"
  report_to_log "License key for SpaceJump: $license_key"

  if [[ -z "$license_key" ]]; then
    report_fail "The SpaceJump license key is empty."
    return 1
  fi

  defaults write $domain "license_is_licensed" -bool true ; success_or_not
  defaults write $domain "license_key" -string "$license_key" ; success_or_not
  defaults write $domain "license_last_validation" -date "$now_utc_as_type_date" ; success_or_not

  invalidate_preferences_cache

  report_end_phase_standard
}

function interactive_set_SpaceJump_to_launch_at_login() {

  report_start_phase_standard

  report "Time to configure SpaceJump! I’ll launch it, and open a window with instructions for next steps"

  launch_app_and_prompt_user_to_act \
    --show-doc "${GMU_DOCS_TO_DISPLAY}/SpaceJump_how_to_configure.md" \
    "$BUNDLE_ID_SPACEJUMP" \
    "Follow the instructions in the Quick Look window to configure SpaceJump."

  report_end_phase_standard
}

function specify_Space_names_in_SpaceJump() {
  # Gather list of Space names and write them to SpaceJump preferences
  # Quits SpaceJump if running. Launches/relaunches SpaceJump at end.
  report_start_phase_standard

  local domain="$DEFAULTS_DOMAINS_SPACEJUMP"

  report_action_taken "Specify Space names in SpaceJump."

  local spaceid_name_mapping_data
  spaceid_name_mapping_data="$(get_spaceid_name_mapping)"

  local plist_path
  plist_path="$(legacy_plist_path_from_domain $domain)"
  create_empty_plist_if_missing "${plist_path}"

  quit_app_by_bundle_id_if_running "$BUNDLE_ID_SPACEJUMP"

  defaults write $domain "spaceNamesByID" -data "$spaceid_name_mapping_data" ; success_or_not

  invalidate_preferences_cache
  launch_app_by_bundle_id_in_background_hidden "$BUNDLE_ID_SPACEJUMP"

  report_end_phase_standard
}

function get_spaceid_name_mapping() {
  # Creates the type -data mapping between (a) SpaceJump Space identifiers and
  # (b) Space names to be passed to defaults write

  report_start_phase_standard

  local spaceid_name_mapping_data
  local spaceid_name_mapping_json='{}'
  local spacejump_spaceid
  local space_name

  local -i space_number

  for (( space_number=1; space_number <= MAXIMUM_NUMBER_OF_MISSION_CONTROL_SPACES; ++space_number )); do

    spacejump_spaceid="$(get_spacejump_spaceid_for_space_number "$space_number")"

    space_name="$(get_space_name_for_space_number "$space_number")"

    report "Space name for Space number $space_number: $space_name"

    # Add (spacejump_spaceid, space_name) pair to mapping
    spaceid_name_mapping_json="$(
      jq \
        --compact-output \
        --arg identity "$spacejump_spaceid" \
        --arg name "$space_name" \
        '.[$identity] = $name' \
        <<< "$spaceid_name_mapping_json"
    )"

  done

  # Encode JSON as hexadecimal
  spaceid_name_mapping_data="$(
    print -rn -- "$spaceid_name_mapping_json" |
      xxd -p -c 0
    )"

  report_to_log "Mapping data:${spaceid_name_mapping_data}"
  print -r -- "$spaceid_name_mapping_data"

  report_end_phase_standard
}

function get_space_name_for_space_number() {
  # Get the name for a Space given its number
  # - If user has USER_ATTRIBUTE_WALLPAPERS, we get the Space name from the wallpaper container for
  #   given Space number.
  # - Otherwise, give Space a generic name based on the given Space number

  report_start_phase "Entering get_space_name_for_space_number : $1 "
  local space_number="${1:?MISSING space_number}"

  local space_name
  local wallpaper_container_path

  if _test_state_for_user_attribute "$USER" "$USER_ATTRIBUTE_WALLPAPERS" 'user'; then
    wallpaper_container_path="$(get_wallpaper_container_path_for_space_number "$space_number")"
    space_name="$(get_space_name_from_wallpaper_container_path "$wallpaper_container_path")"
  else
    space_name="Space ${space_number}"
  fi

  report "Returning Space name for Space number: ${space_number}: ${space_name}"

  print -r -- "$space_name"

  report_end_phase "Leaving get_space_name_for_space_number : $1 "
}

function get_spacejump_spaceid_for_space_number() {
  # Looks up in com.apple.spaces, and returns, the UUID (or 'pos:Main:1' for Space 1) for given Space number.
  #
  # Space 1 has no UUID and is identified as:
  #   pos:Main:1
  #
  # Other Spaces are identified as:
  #   uuid:SOME-UUID

  local -i space_number="${1:?missing space number}"
  report_start_phase "Entering get_spacejump_spaceid_for_space_number : $1 "

  validate_number_of_mission_control_space "$space_number"

  local space_uuid
  local spaceid

  local -i spaces_array_index
  spaces_array_index=$(( space_number - 1 ))

  if (( space_number == 1 )); then
    spaceid='pos:Main:1'
  else
    if ! space_uuid="$(
      defaults export com.apple.spaces - |
        plutil \
          -extract \
          "SpacesDisplayConfiguration.Management Data.Monitors.0.Spaces.${spaces_array_index}.uuid" \
          raw \
          -
    )"; then
      report_fail "Could not obtain the UUID for Mission Control Space ${space_number}."
      return 1
    fi

    if [[ -z "$space_uuid" ]]; then
      report_fail "Mission Control Space ${space_number} has no UUID."
      return 1
    fi

    spaceid="uuid:${space_uuid}"
  fi

  report "SpaceJump UUID for Space ${space_number}: ${spaceid}"
  print -r -- "$spaceid"

  report_end_phase "Leaving get_spacejump_spaceid_for_space_number : $1 "
}

function get_space_name_from_wallpaper_container_path() {
  # Returns the name of a Space encoded in the path of a file or subdirectory.
  # The name of the file or subdirectory is assumed to be in the form:
  #   '12_Project_X', where the prefix is `1_`, …, `16_`.
  #   Each underscore in the name is replaced with a space.

  report_start_phase_standard

  local path_of_file_or_subdirectory
  path_of_file_or_subdirectory="${1:?MISSING path_of_file_or_subdirectory}"

  local name_of_file_or_subdirectory
  local name_of_space

  # Remove directory path
  name_of_file_or_subdirectory="${path_of_file_or_subdirectory:t}"

  if [[ "$name_of_file_or_subdirectory" != <1-16>_* ]]; then
    report_fail "Wallpaper item lacks a numeric Space prefix: ${name_of_file_or_subdirectory}"
    return 1
  fi

  name_of_space="${name_of_file_or_subdirectory#<1-16>_}"

  if [[ -f "$path_of_file_or_subdirectory" ]]; then
    # Remove extension when path is a regular file
    name_of_space="${name_of_space:r}"
  elif [[ ! -d "$path_of_file_or_subdirectory" ]]; then
    report_fail "Wallpaper item is neither a regular file nor a directory: ${path_of_file_or_subdirectory}"
    return 1
  fi

  # Replace embedded underscores with a space
  name_of_space="${name_of_space//_/ }"

  report "Name of Space decoded from wallpaper container path: ${name_of_space}"

  print -r -- "$name_of_space"

  report_end_phase_standard
}

function get_license_key_for_spacejump() {
  # Retrieve license key for SpaceJump from SPACEJUMP_LICENSE_KEY_FILE.
  report_start_phase_standard

  local license_key_file="$SPACEJUMP_LICENSE_KEY_FILE"
  local license_key=""
  local line

  if [[ ! -f "$license_key_file" || ! -r "$license_key_file" ]]; then
    report_fail "SpaceJump license key file does not exist or is not readable: $license_key_file"
    return 1
  fi

  # Read contents of license_key_file, skip initial comments (i.e., beginning with '#') and initial blank lines.
  # Trim leading and trailing white space of first other line, and return residual string.
  while IFS= read -r line || [[ -n "$line" ]]; do
    # Skip initial comments and blank/whitespace-only lines.
    [[ "$line" == \#* ]] && continue

    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -z "$line" ]] && continue

    license_key="$line"
    break
  done < "$license_key_file"

  if [[ -z "$license_key" ]]; then
    report_fail "No SpaceJump license key found in: $license_key_file"
    return 1
  fi

  report_to_log "License key for SpaceJump: $license_key"
  print -r -- "$license_key"

  report_end_phase_standard
}
