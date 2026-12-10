#!/usr/bin/env zsh

# define_apps_for_dock is where states derived from user attributes are used to decide,
# for each user, which apps go in that user’s Dock.

function bootstrap_dock() {
  # To be run only once per user to initially populate the persistent apps of,
  # and add a directory of Finder alias files to, the Dock.
  # Removes all persistent apps prior to repopulating the persistent apps but
  # leaves existing persistent-others (the document side of the Dock) items alone.

  report_start_phase_standard

  bootstrap_dock_persistent_apps

  # Add designated directory of Finder alias files to Dock
  create_directory_for_aliases_for_Dock                    # scripts/installations/make_directory_for_Dock_aliases.sh
  add_designated_directory_of_Finder_alias_files_to_Dock

  report_end_phase_standard
}

function bootstrap_dock_persistent_apps() {
  # To be run only once per user to initially populate the persistent apps of the Dock.
  # Removes all persistent apps prior to repopulating the persistent apps but
  # leaves existing persistent-others (the document side of the Dock) items alone.

  report_start_phase_standard
  local -a apps_for_dock

  # Add desired apps to Dock
  apps_for_dock=( "${(@f)$(define_apps_for_dock)}" )
  bootstrap_dock_given_apps_for_dock "${apps_for_dock[@]}"

  report_end_phase_standard
}

function bootstrap_dock_given_apps_for_dock() {
  # Constructs Dock arrangement from supplied array apps_for_dock.
  # Empties app side of Dock. Leaves document side (persistent-others) of Dock alone.

  report_start_phase_standard

  local -a apps_for_dock=("$@")

  report_action_taken "Bootstrap-only initial population of the Dock."

  local dock_item
  local domain="com.apple.dock"

  local plist_path
  plist_path="$(legacy_plist_path_from_domain "$domain")"

  report_action_taken_to_log "Ensure plist for Dock exists at $plist_path"
  create_empty_plist_if_missing "${plist_path}" ; success_or_not

  local dock_persistent_apps_key="persistent-apps"

  report_action_taken_to_log "Remove all persistent apps from Dock in preparation for repopulation"
  defaults delete "$domain" "$dock_persistent_apps_key" ; success_or_not
  kill_the_dock_metaphorically

  # Initialize the array
  report_action_taken_to_log "Initialize persistent-apps array"
  defaults write "$domain" "$dock_persistent_apps_key" -array ; success_or_not

  for app in "${apps_for_dock[@]}"; do
    report_adjust_setting "App $app added to Dock"
    dock_item="$(dock_app_entry $app)"
    defaults write "$domain" "$dock_persistent_apps_key" -array-add "$dock_item" ; success_or_not
  done

  kill_the_dock_metaphorically

  report_end_phase_standard
}

function add_designated_directory_of_Finder_alias_files_to_Dock() {
  # Adds the designated directory ($DIRECTORY_OF_ALIASES_FOR_DOCK) of Finder alias files to Dock.

  report_start_phase_standard
  local already_present dock_item
  local domain="com.apple.dock"
  local file_url

  # convert_filesystem_path_to_file_url is from GenoMac-shared/scripts/helpers-files.sh
  file_url="$(convert_filesystem_path_to_file_url "$DIRECTORY_OF_ALIASES_FOR_DOCK")"
  file_url="${file_url%/}/"

  already_present="$(dock_persistent_others_contains_file_url "$file_url")"

  if [[ "$already_present" == "true" ]]; then
    report_to_log "Skipping adding designated directory of Finder alias files to Dock, because that directory is already in the Dock."
    report_end_phase_standard
    return 0
  fi

  dock_item="$(dock_directory_entry "$file_url")"

  report_action_taken "Add aliases-for-Dock directory to the Dock"
  defaults write $domain persistent-others -array-add "$dock_item" ; success_or_not

  report_end_phase_standard
}

function define_apps_for_dock() {
  # Compile and order apps to populate the Dock depending on user’s attributes.
  #
  # Each app in apps_for_dock is referenced by its full path.
  # NOTE, IN PARTICULAR, for Apple’s own apps:
  # - Except for Safari, an Apple app (a) *appears* to live in /Applications (or /Applications/Utilities)
  #   but in fact (b) it actually lives in /System/Applications (or, respectively, /System/Applications/Utilities).
  # - It is necessary to specify an Apple app by its *actual* path, not its apparent path.
  # - Safari is exceptional:
  #   - /Applications/Safari.app is symlinked to /System/Cryptexes/App/System/Applications/Safari.app
  #   - Presumably that is the path that must be specified to add Safari to the Dock, though I haven’t tested it (but
  #     have seen evidence to support this).

  report_start_phase_standard

  # Define actual paths to apps: Apple
  local actual_path_to_app_Activity_Monitor="/System/Applications/Utilities/Activity Monitor.app"
  local actual_path_to_app_Disk_Utility="/System/Applications/Utilities/Disk Utility.app"
  local actual_path_to_app_Mail_app="/System/Applications/Mail.app"
  local actual_path_to_app_Safari="/System/Cryptexes/App/System/Applications/Safari.app"
  local actual_path_to_app_System_Settings="/System/Applications/System Settings.app"
  local actual_path_to_app_Terminal="/System/Applications/Utilities/Terminal.app"

  # Define actual paths to apps: non-Apple
  local actual_path_to_app_1Password="/Applications/1Password.app"
  local actual_path_to_app_ChatGPT="/Applications/ChatGPT.app"
  local actual_path_to_app_Claude="/Applications/Claude.app"
  local actual_path_to_app_DaisyDisk="/Applications/DaisyDisk.app"
  local actual_path_to_app_Downie="/Applications/Downie 4.app"
  local actual_path_to_app_Elmedia_Video_Player="/Applications/Elmedia Player.app"
  local actual_path_to_app_GraphicConverter="/Applications/GraphicConverter 12.app"
  local actual_path_to_app_Helium="/Applications/Helium.app"
  local actual_path_to_app_HIARCS_Chess_Explorer_Pro="/Applications/HIARCS Chess Explorer Pro.app"
  local actual_path_to_app_iTerm="/Applications/iTerm.app"
  local actual_path_to_app_Microsoft_Word="/Applications/Microsoft Word.app"
  local actual_path_to_app_Name_Mangler="/Applications/Name Mangler 3.app"
  local actual_path_to_app_Obsidian="/Applications/Obsidian.app"
  local actual_path_to_app_OfficeTime="/Applications/OfficeTime.app"
  local actual_path_to_app_Proton_Mail_Bridge="/Applications/Proton Mail Bridge.app"
  local actual_path_to_app_Raindrop_io="/Applications/Raindrop.io.app"
  local actual_path_to_app_Tower="/Applications/Tower.app"
  local actual_path_to_app_Waterfox="/Applications/Waterfox.app"
  local actual_path_to_app_Zed="/Applications/Zed.app"

  ############### Construct apps_for_dock

  # 1Password is unconditional
  report_adjust_setting "Add 1Password to Dock"
  local -a apps_for_dock=(
    "$actual_path_to_app_1Password"
  )

  # OfficeTime.app
  if test_genomac_user_state "$SESH_OFFICETIME_USER_WANTS_IT"; then
    report_adjust_setting "Add OfficeTime to Dock"
    apps_for_dock+=( "$actual_path_to_app_OfficeTime" )
  fi

  # Mail.app
  if test_genomac_user_state "$SESH_APPLE_MAIL_APP_USER_WANTS_IT"; then
    report_adjust_setting "Add Mail.app to Dock"
    apps_for_dock+=( "$actual_path_to_app_Mail_app" )
  fi

  # Proton Mail Bridge.app
  if test_genomac_user_state "$SESH_PROTON_MAIL_BRIDGE_USER_WANTS_IT"; then
    report_adjust_setting "Add Proton Mail Bridge to Dock"
    apps_for_dock+=( "$actual_path_to_app_Proton_Mail_Bridge" )
  fi

  # Safari is only browser in Dock for barebones; otherwise Waterfox and Helium
  # (which empirically rise and fall together, adjacent in the Dock)
  if test_genomac_user_state "$SESH_USER_WANTS_ONLY_BAREBONES_CONFIG"; then
    report_adjust_setting "Add Safari to Dock"
    apps_for_dock+=( "$actual_path_to_app_Safari" )
  else
    report_adjust_setting "Add Waterfox to Dock"
    report_adjust_setting "Add Helium to Dock"
    apps_for_dock+=(
      "$actual_path_to_app_Waterfox"
      "$actual_path_to_app_Helium"
    )
  fi

  # Safari
  if test_genomac_user_state "$SESH_SAFARI_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Safari to Dock"
    apps_for_dock+=( "$actual_path_to_app_Safari" )
  fi

  # Raindrop.io
  if test_genomac_user_state "$SESH_RAINDROP_IO_USER_WANTS_IT"; then
    report_adjust_setting "Add Raindrop.io to Dock"
    apps_for_dock+=( "$actual_path_to_app_Raindrop_io" )
  fi

  # Obsidian
  if test_genomac_user_state "$SESH_OBSIDIAN_USER_WANTS_IT"; then
    report_adjust_setting "Add Obsidian to Dock"
    apps_for_dock+=( "$actual_path_to_app_Obsidian" )
  fi

  # Microsoft Word
  if test_genomac_user_state "$SESH_MICROSOFT_WORD_USER_WANTS_IT"; then
    report_adjust_setting "Add Microsoft Word to Dock"
    apps_for_dock+=( "$actual_path_to_app_Microsoft_Word" )
  fi

  # GraphicConverter
  if test_genomac_user_state "$SESH_GRAPHICCONVERTER_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add GraphicConverter to Dock"
    apps_for_dock+=( "$actual_path_to_app_GraphicConverter" )
  fi

  # Elmedia Video Player
  if test_genomac_user_state "$SESH_ELMEDIA_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Elmedia Video Player to Dock"
    apps_for_dock+=( "$actual_path_to_app_Elmedia_Video_Player" )
  fi

  # HIARCS Chess Explorer Pro
  if test_genomac_user_state "$SESH_HIARCS_CHESS_EXPLORER_PRO_USER_WANTS_IT"; then
    report_adjust_setting "Add HIARCS Chess Explorer Pro to Dock"
    apps_for_dock+=( "$actual_path_to_app_HIARCS_Chess_Explorer_Pro" )
  fi

  # Downie
  if test_genomac_user_state "$SESH_DOWNIE_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Downie to Dock"
    apps_for_dock+=( "$actual_path_to_app_Downie" )
  fi

  # Name Mangler
  if test_genomac_user_state "$SESH_NAME_MANGLER_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Name Mangler to Dock"
    apps_for_dock+=( "$actual_path_to_app_Name_Mangler" )
  fi

  # iTerm is unconditional:
  # Needed by every GenoMac-configured user, even non-developers in order to run GenoMac-user
  report_adjust_setting "Add iTerm to Dock"
  apps_for_dock+=( "$actual_path_to_app_iTerm" )

  # Developer apps: ChatGPT, Claude, Zed, and Tower
  # ChatGPT
  if test_genomac_user_state "$SESH_CHATGPT_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add ChatGPT to Dock"
    apps_for_dock+=( "$actual_path_to_app_ChatGPT" )
  fi

  # Claude
  if test_genomac_user_state "$SESH_CLAUDE_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Claude to Dock"
    apps_for_dock+=( "$actual_path_to_app_Claude" )
  fi

  # Zed
  if test_genomac_user_state "$SESH_ZED_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Zed to Dock"
    apps_for_dock+=( "$actual_path_to_app_Zed" )
  fi

  # Tower
  if test_genomac_user_state "$SESH_TOWER_USER_WANTS_IT_IN_DOCK"; then
    report_adjust_setting "Add Tower to Dock"
    apps_for_dock+=( "$actual_path_to_app_Tower" )
  fi

  # if test_genomac_user_state "$SESH_USER_IS_A_DEVELOPER"; then
  #   apps_for_dock+=(
  #     "$actual_path_to_app_Zed"
  #     "$actual_path_to_app_Tower"
  #   )
  # fi

  # System Settings is unconditional
  apps_for_dock+=( "$actual_path_to_app_System_Settings" )

#   # Activity Monitor
#   if test_genomac_user_state "$SESH_USER_IS_A_DEVELOPER" ||
#      test_genomac_user_state "$SESH_USER_IS_A_MAC_ADMIN"
#   then
#     apps_for_dock+=( "$actual_path_to_app_Activity_Monitor" )
#   fi

  # Activity Monitor is unconditional
  apps_for_dock+=( "$actual_path_to_app_Activity_Monitor" )

  # Disk Utility
  if test_genomac_user_state "$SESH_USER_IS_A_MAC_ADMIN" ||
     test_genomac_user_state "$SESH_USER_IS_AN_ACCOUNT_SWITCHER"
  then
    apps_for_dock+=( "$actual_path_to_app_Disk_Utility" )
  fi

  # DaisyDisk
  if test_genomac_user_state "$SESH_DAISYDISK_USER_WANTS_IT_IN_DOCK"; then
    apps_for_dock+=( "$actual_path_to_app_DaisyDisk" )
  fi

  # Return array by printing one array element per line.
  print -r -l -- "${apps_for_dock[@]}"

  report_end_phase_standard
}

function dock_app_entry() {
  # Function takes single argument of the full path of the app to add to the Dock.
  # Outputs the dictionary entry for this app’s tile, inserting the supplied argument into `_CFURLString`.
  printf '<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>%s</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>' "$1"
}

function kill_the_dock_metaphorically() {
  report_start_phase_standard

  report_action_taken_to_log "Killing Dock (metaphorically)."
  killall Dock 2>/dev/null || true ; success_or_not

  report_end_phase_standard
}

function dock_persistent_others_contains_file_url() {
  # Outputs true or false; errors terminate execution.
  report_start_phase_standard >&2

  local file_url="$1"
  local result

  result="$(
    defaults export com.apple.dock - |
      python3 -c '
import plistlib
import sys

dock = plistlib.loads(sys.stdin.buffer.read())
url = sys.argv[1]

found = any(
    tile.get("tile-data", {})
        .get("file-data", {})
        .get("_CFURLString") == url
    for tile in dock.get("persistent-others", [])
)

print("true" if found else "false")
' "$file_url"
  )"

  report_end_phase_standard >&2
  print -r -- "$result"
}

#  function dock_persistent_others_contains_file_url() {
#    # Outputs 'true' or 'false' if supplied file URL already exists in the Dock.
#    report_start_phase_standard
#    local file_url="$1"
#
#    defaults export com.apple.dock - |
#      plutil -convert json -o - - |
#      jq -r --arg url "$file_url" '
#        any(
#          .["persistent-others"][]?;
#          .["tile-data"]["file-data"]["_CFURLString"] == $url
#        )
#      '
#    report_end_phase_standard
#  }

function dock_directory_entry() {
  # Takes an encoded file URL for the directory to add to the Dock.
  # Outputs the XML dictionary for the directory’s tile.

  report_start_phase_standard

  local file_url="${1:?Expected an encoded directory file URL}"

  local escaped_url

  escaped_url="$(jq -nr --arg url "$file_url" '$url | @html')"

  printf '<dict>
    <key>tile-data</key><dict>
      <key>file-data</key><dict>
        <key>_CFURLString</key><string>%s</string>
        <key>_CFURLStringType</key><integer>15</integer>
      </dict>
    </dict>
    <key>tile-type</key><string>directory-tile</string>
  </dict>\n' "$escaped_url"

  report_end_phase_standard
}
