#!/usr/bin/env zsh


function conditionally_process_user_attribute_states() {
  # Process user-attribute states, if not already done this session.
  report_start_phase_standard

  run_if_user_has_not_done "$SESH_USER_ATTRIBUTE_STATES_HAVE_BEEN_PROCESSED" \
    process_user_attribute_states \
    "Skipping processing user-attribute states, because it’s already been done this session."

  report_end_phase_standard
}

function process_user_attribute_states() {
  # Process user-attribute states
  report_start_phase_standard

  transfer_system_scoped_user_attribute_states_to_user_scoped
  set_user_preferences_from_attributes

  report_end_phase_standard
}

function set_user_preferences_from_attributes() {
  # Sets preference flags based on user’s user attributes
  report_start_phase_standard
  local attribute_name
  local short_name
  local state_prefix
  local user_scoped_state_string

  local -a user_scoped_state_strings

  # Collect user-scoped user-attribute state strings for current user
  short_name="$(short_name_of_user_from_HOME)"
  state_prefix="$(construct_state_string_for_user_and_attribute --user-only "$short_name")"

  _state_strings_with_prefix \
    "${state_prefix}" \
    "user"
  user_scoped_state_strings=("${reply[@]}")

  for user_scoped_state_string in "${user_scoped_state_strings[@]}"; do
    attribute_name="$(get_attribute_name_from_user_attribute_state_string "$user_scoped_state_string")"
    set_user_preferences_for_attribute "$attribute_name"
  done

  # Several user attributes turn on SESH_USER_IS_A_DEVELOPER. The implications of that are manifested here.
  if test_genomac_user_state "$SESH_USER_IS_A_DEVELOPER"; then
    report_action_taken_to_log "Turn on flags for Git and GitHub configuration."
    set_genomac_user_state "$SESH_USER_WANTS_TO_COMMIT_ON_GITHUB"
    set_genomac_user_state "$SESH_1PASSWORD_USER_WANTS_TO_CONFIGURE_SSH_AGENT"
    set_genomac_user_state "$SESH_REPOSITORIES_DIRECTORY_USER_WANTS_IT"
    set_genomac_user_state "$SESH_CHATGPT_USER_WANTS_IT_IN_DOCK"
    set_genomac_user_state "$SESH_CLAUDE_USER_WANTS_IT_IN_DOCK"
    set_genomac_user_state "$SESH_ZED_USER_WANTS_IT_IN_DOCK"
    set_genomac_user_state "$SESH_TOWER_USER_WANTS_IT_IN_DOCK"
  fi

  report_end_phase_standard
}

function set_user_preferences_for_attribute() {
  # Sets preference flags for the supplied attribute
  report_start_phase_standard
  local attribute_name
  attribute_name="${1:?MISSING/EMPTY attribute_name}"

  report_action_taken_to_log "Setting user preferences for attribute: ${attribute_name}"

  case "$attribute_name" in
    "${USER_ATTRIBUTE_TOUCH_ID_ROOT}"*)
      # touchid attributes are encoded with a suffix signalling which finger that user
      # is assigned. Thus, we match the attribute name only against its common prefix.
      # E.g., `USER_ATTRIBUTE∞§¶jim¶§∞touchid¶∞§R2§∞¶.state`
      #
      # HINT: USER_ATTRIBUTE_TOUCH_ID_ROOT="touchid${GENOMAC_STATE_STRING_DELIMITER_X}"
      # HINT: GENOMAC_STATE_STRING_DELIMITER_X="¶∞§"
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_TOUCH_ID_ROOT}*"
      set_genomac_user_state "$SESH_TOUCH_ID_USER_WANTS_IT"
      set_SESH_state_for_user_touch_id_choice_from_attribute_name "$attribute_name"
      ;;
    "${USER_ATTRIBUTE_BAREBONES}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_BAREBONES}"
      set_genomac_user_state "$SESH_USER_WANTS_ONLY_BAREBONES_CONFIG"
      ;;
    "${USER_ATTRIBUTE_CHATGPT_IN_DOCK}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_CHATGPT_IN_DOCK}"
      set_genomac_user_state "$SESH_CHATGPT_USER_WANTS_IT_IN_DOCK"
    ;;
    "${USER_ATTRIBUTE_CHESSPLAYER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_CHESSPLAYER}"
      set_genomac_user_state "$SESH_USER_IS_A_CHESSPLAYER"
      set_genomac_user_state "$SESH_HIARCS_CHESS_EXPLORER_PRO_USER_WANTS_IT"

      # NOTE: SESH_CHESSVISION_AI_USER_WANTS_IT and PERM_CHESSVISION_AI_HAS_BEEN_CONFIGURED are
      #       not currently used. Configuring Chessvision currently is so lightweight that it’s
      #       not worth carving it out in order to conditionally skip it.
      set_genomac_user_state "$SESH_CHESSVISION_AI_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_DEVELOPER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_DEVELOPER}"
      set_genomac_user_state "$SESH_USER_IS_A_DEVELOPER"
      ;;
    "${USER_ATTRIBUTE_DOWNIE}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_DOWNIE}"
      set_genomac_user_state "$SESH_DOWNIE_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_DOWNIE_IN_DOCK}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_DOWNIE_IN_DOCK}"
      set_genomac_user_state "$SESH_DOWNIE_USER_WANTS_IT_IN_DOCK"
      ;;
    "${USER_ATTRIBUTE_DROPBOX}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_DROPBOX}"
      set_genomac_user_state "$SESH_DROPBOX_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_ELMEDIA_PLAYER_IN_DOCK}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_ELMEDIA_PLAYER_IN_DOCK}"
      set_genomac_user_state "$SESH_ELMEDIA_USER_WANTS_IT_IN_DOCK"
      ;;
    "${USER_ATTRIBUTE_EMAILER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_EMAILER}"
      set_genomac_user_state "$SESH_INTERNET_ACCOUNTS_USER_WANTS_IT"
      set_genomac_user_state "$SESH_APPLE_MAIL_APP_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_GENOMAC_DEVELOPER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_GENOMAC_DEVELOPER}"
      set_genomac_user_state "$SESH_USER_IS_A_GENOMAC_DEVELOPER"
      set_genomac_user_state "$SESH_USER_IS_A_DEVELOPER"
      set_genomac_user_state "$SESH_DAISYDISK_USER_WANTS_IT_IN_DOCK"
      ;;
    "${USER_ATTRIBUTE_GRAPHICCONVERTER_IN_DOCK}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_GRAPHICCONVERTER_IN_DOCK}"
      set_genomac_user_state "$SESH_GRAPHICCONVERTER_USER_WANTS_IT_IN_DOCK"
      ;;
    "${USER_ATTRIBUTE_INTERNET_ACCOUNTS}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_INTERNET_ACCOUNTS}"
      set_genomac_user_state "$SESH_INTERNET_ACCOUNTS_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_MAC_ADMIN}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_MAC_ADMIN}"
      set_genomac_user_state "$SESH_USER_IS_A_MAC_ADMIN"
      set_genomac_user_state "$SESH_FINDER_SHOW_DRIVES_ON_DESKTOP"
      set_genomac_user_state "$SESH_DAISYDISK_USER_WANTS_IT_IN_DOCK"
      set_genomac_user_state "$SESH_SAFARI_USER_WANTS_IT_IN_DOCK"
      ;;
    "${USER_ATTRIBUTE_MICROSOFT_WORD}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_MICROSOFT_WORD}"
      set_genomac_user_state "$SESH_MICROSOFT_WORD_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_MISSION_CONTROL_ALL_SPACES}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_MISSION_CONTROL_ALL_SPACES}"
      set_genomac_user_state "$SESH_MISSION_CONTROL_USER_WANTS_IT_ALL"
      set_genomac_user_state "$SESH_SPACEJUMP_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_NAME_MANGLER_IN_DOCK}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_NAME_MANGLER_IN_DOCK}"
      set_genomac_user_state "$SESH_NAME_MANGLER_USER_WANTS_IT_IN_DOCK"
      ;;
    "${USER_ATTRIBUTE_NOTION_USER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_NOTION_USER}"
      set_genomac_user_state "$SESH_NOTION_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_OBSIDIAN_USER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_OBSIDIAN_USER}"
      set_genomac_user_state "$SESH_OBSIDIAN_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_OFFICETIME}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_OFFICETIME}"
      set_genomac_user_state "$SESH_OFFICETIME_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_PROTON_DRIVE_USER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_PROTON_DRIVE_USER}"
      set_genomac_user_state "$SESH_PROTON_DRIVE_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_PROTON_MAIL_BRIDGE_USER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_PROTON_MAIL_BRIDGE_USER}"
      set_genomac_user_state "$SESH_PROTON_MAIL_BRIDGE_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_RAINDROP_IO}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_RAINDROP_IO}"
      set_genomac_user_state "$SESH_RAINDROP_IO_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_SAFARI_IN_DOCK}")
	  report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_SAFARI_IN_DOCK}"
	  set_genomac_user_state "$SESH_SAFARI_USER_WANTS_IT_IN_DOCK"
	  ;;
    "${USER_ATTRIBUTE_SWITCHER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_SWITCHER}"
      set_genomac_user_state "$SESH_USER_IS_AN_ACCOUNT_SWITCHER"
      set_genomac_user_state "$SESH_WALLPAPER_SWITCHER_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_SYNC_COM}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_SYNC_COM}"
      set_genomac_user_state "$SESH_SYNC_COM_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_WALLPAPERS}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_WALLPAPERS}"
      set_genomac_user_state "$SESH_WALLPAPERS_USER_WANTS_THEM"
      ;;
    "${USER_ATTRIBUTE_YOUTUBE_WATCHER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_YOUTUBE_WATCHER}"
      set_genomac_user_state "$SESH_USER_WATCHES_YOUTUBE"
      set_genomac_user_state "$SESH_HELIUM_EXTENSION_YOUTUBE_ENHANCER_USER_WANTS_IT"
      set_genomac_user_state "$SESH_WATERFOX_EXTENSION_YOUTUBE_ENHANCER_USER_WANTS_IT"
      ;;
    "${USER_ATTRIBUTE_IS_USER_CONFIGURER}")
      report_action_taken_to_log "Setting preferences for attribute: ${USER_ATTRIBUTE_IS_USER_CONFIGURER}"
      set_genomac_user_state "$SESH_USER_IS_USER_CONFIGURER"
      set_genomac_user_state "$SESH_WALLPAPER_CONFIGURER_USER_WANTS_IT"
      set_genomac_user_state "$SESH_DAISYDISK_USER_WANTS_IT_IN_DOCK"
      set_genomac_user_state "$SESH_SAFARI_USER_WANTS_IT_IN_DOCK"
      ;;
    *)
      report_warning "No user-preference behavior is defined for attribute: $attribute_name"
      ;;
  esac

  report_end_phase_standard
}

function transfer_system_scoped_user_attribute_states_to_user_scoped() {
  # For the current user, transfer system-scoped user-attribute states for this
  # user to become user-scoped user-attribute states.
  #
  # For a given user-name/attribute pair, the (a) system-scoped state string is
  # identical to the (b) user-scoped state string. Therefore we can simply echo
  # the system-scoped string back into the user-scoped state string.
  #
  # TODO: Why am I transferring these system-scoped user-attribute state files to
  #       become user-scoped state files—when I’m not then deleting the
  #       system-scoped state files (as I had originally intended but changed my
  #       mind so that user attributes can be updated by GenoMac-system over time)?
  #       It seems like I could just as easily read the system-scoped state filese
  #       directly when harvesting a user’s user attributes.

  report_start_phase_standard
  local short_name
  local state_prefix
  local system_scoped_state_string
  local -a system_scoped_state_strings

  # Collect system-scoped user-attribute state strings for current user
  short_name="$(short_name_of_user_from_HOME)"
  state_prefix="$(construct_state_string_for_user_and_attribute --user-only "$short_name")"

  _state_strings_with_prefix \
    "${state_prefix}" \
    "system"
  system_scoped_state_strings=("${reply[@]}")

  # Delete current set of user-scoped user-attribute state strings for this user.
  #   This addresses the possibility that (a) a particular attribute was set in the
  #   past but (b) this attribute has been deleted from system-state user-attribute
  #   states. Clearing current set of user-scoped user-attribute state strings for
  #   this user ensures that the new set of user-scoped user-attribute state strings
  #   will mirror the system-scoped user-attribute state strings for this user.
  delete_all_user_states_matching_prefix "$state_prefix"    # GenoMac-shared/scripts/helpers-state.sh

  # Save the system-scoped state strings, without transformation, as user-scoped
  # state strings.
  for system_scoped_state_string in "${system_scoped_state_strings[@]}"; do
    set_genomac_user_state "$system_scoped_state_string"
  done

  report_end_phase_standard
}
