#!/usr/bin/env zsh

# Source required files
safe_source "${GMU_INSTALLATION_SCRIPTS}/install_witch_prefpane.sh"
safe_source "${GMU_INSTALLATION_SCRIPTS}/make_development_clones.sh"
safe_source "${GMU_INSTALLATION_SCRIPTS}/make_directory_for_Dock_aliases.sh"
safe_source "${GMU_INSTALLATION_SCRIPTS}/make_repositories_directory_for_developers.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/alias_objects_to_Dock.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/helpers-toolbars.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_ask_initial_questions.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_1password.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_alfred.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_downie.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_dropbox.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_helium.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_keyboard_maestro.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_notion.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_obsidian.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_proton_drive.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_proton_mail_bridge.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_screensaver.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_configure_touch_id.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_create_mission_control_spaces.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_set_git_config_user.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/interactive_set_waterfox_extension_preferences.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/perform_basic_third_party_app_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/perform_initial_bootstrap_operations.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/perform_stow_dotfiles.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/process_user_attributes.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_apps_to_launch_at_login.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_barebones_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_bettertouchtool_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_finder_sidebar_favorites.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_hiarcs_ce_pro_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_linkler_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_mail_app_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_microsoft_word_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_mission_control_assign_to_options.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_spacejump_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_wallpapers.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_waterfox_settings.sh"
safe_source "${GMU_SETTINGS_SCRIPTS}/set_witch_settings.sh"

function subdermis() {

  report_start_phase_standard

  # TODO:
  # - Consider adding environment variable SESH_FORCED_LOGOUT_DIRTY to avoid gratuitous logouts.
  #   An action requiring --forced-logout would (a) set this state rather than immediately
  #   triggering a logout.
  #   - Requires new function `hypervisor_forced_logout_if_dirty`
  #   - Possibly should also require a `defaults write` helper that first does a `defaults read`
  #     and then does the defaults write only if it would change state. Only if it would change
  #     state, then set a dirty flag.

  output_hypervisor_welcome_banner "$GENOMAC_SCOPE_USER"      # GenoMac-shared/scripts/helpers-hypervisor.sh
  set_genomac_user_state "$SESH_SESSION_HAS_STARTED"

  conditionally_ask_and_set_verbosity_preference       # scripts/settings/interactive_ask_initial_questions.sh
  keep_sudo_alive                                      # GenoMac-shared/scripts/helpers-mac-and-terminal-environment.sh
  interactive_ensure_terminal_has_fda                  # GenoMac-shared/scripts/helpers-mac-and-terminal-environment.sh

  conditionally_process_user_attribute_states          # scripts/settings/process_user_attributes.sh.

  ############### BEGIN BAREBONES CONFIGURATION ###############
  conditionally_perform_barebones_user_level_settings  # scripts/settings/set_barebones_settings.sh
  conditionally_interactive_configure_touch_ID         # scripts/settings/interactive_configure_touch_id.sh

  conditionally_basically_configure_1Password          # scripts/settings/interactive_configure_1password.sh

  ############### BELOW THIS POINT: 1Password credentials are available ###############

  # Configuration of Proton Drive is so early because, mysteriously and disappointingly, installation of Proton Drive
  # often fails unless it’s performed very early in the a user’s configuration
  #
  # 2026_10_13_0910 Now I have Proton Drive 3.1.0, which has shown promise, but still installing Proton Drive ASAP
  # after configuring Dropbox
  # conditionally_configure_Proton_Drive                # scripts/settings/interactive_configure_proton_drive.sh

  conditionally_set_single_space_wallpaper              # scripts/settings/set_wallpapers.sh

  # Execute barebones bootstrap steps
  conditionally_perform_initial_bootstrap_operations    # scripts/settings/perform_initial_bootstrap_operations.sh
  conditionally_perform_basic_third_party_app_settings  # scripts/settings/perform_basic_third_party_app_settings.sh
  conditionally_interactive_configure_screensaver       # scripts/settings/interactive_configure_screensaver.sh

  if test_genomac_user_state "$SESH_USER_WANTS_ONLY_BAREBONES_CONFIG"; then
    set_screen_capture_destination_for_barebones_user   # scripts/settings/set_screen_capture_settings.sh
    conditionally_bootstrap_finder_sidebar_favorites_for_barebones_user # scripts/settings/set_finder_sidebar_favorites.sh

    report "User wants only barebones configuration, so I’m ending here."
    end_of_subdermis_cleanup
    report_end_phase_standard
    return 0
  fi

  ############### END BAREBONES CONFIGURATION ###############

  conditionally_further_configure_1Password             # scripts/settings/interactive_configure_1password.sh

  conditionally_set_git_config_user                     # scripts/settings/interactive_set_git_config_user.sh
  conditionally_stow_dotfiles                           # scripts/settings/perform_stow_dotfiles.sh

  # Configuring Waterfox (the default browser) and its extensions (e.g., 1Password) now to make Dropbox easier to sign into via passkey
  conditionally_implement_waterfox_settings_and_install_extensions # scripts/settings/set_waterfox_settings.sh
  interactive_set_preferences_for_waterfox_extensions   # scripts/settings/interactive_set_waterfox_extension_preferences.sh

  conditionally_configure_Dropbox                       # scripts/settings/interactive_configure_dropbox.sh

  # Configuration of Proton Drive comes after configuring Dropbox because there *may* be user-specific instructions
  # stored in the user’s Dropbox
  conditionally_configure_Proton_Drive                  # scripts/settings/interactive_configure_proton_drive.sh

  # Configuration of Internet Accounts and Mail.app relies on Dropbox only because there *may* be user-specific
  # instructions stored in the user’s Dropbox
  conditionally_configure_internet_accounts_and_mail_app      # scripts/settings/set_mail_app_settings.sh
  conditionally_interactive_configure_helium_and_extensions   # scripts/settings/interactive_configure_helium.sh

  # Bootstrap: Create additional Mission Control Spaces
  conditionally_create_additional_mission_control_spaces      # scripts/settings/interactive_create_mission_control_spaces.sh

  # Bootstrap: If user has 'developer' attribute, create ~/Repositories directory to hold clones
  conditionally_create_repositories_directory_for_developers  # scripts/installations/make_repositories_directory_for_developers.sh

  conditionally_prompt_user_to_configure_1Password_SSH_settings_for_GitHub # scripts/settings/interactive_configure_1password.sh

  # If user has 'genomac-developer' attribute, create additional local clones of GenoMac-system, GenoMac-user,
  # GenoMac-shared, and GenoMac-private at ~/Repositories/Project_GenoMac
  conditionally_clone_GenoMac_repos_for_development     # scripts/installations/make_development_clones.sh

  conditionally_interactive_configure_Notion            # scripts/settings/interactive_configure_notion.sh

  conditionally_interactive_configure_Obsidian          # scripts/settings/interactive_configure_obsidian.sh

  conditionally_configure_microsoft_word                # scripts/settings/set_microsoft_word_settings.sh

  ############### (Further) configure apps that rely upon Dropbox having synced ###############

  if test_genomac_user_state "$PERM_DROPBOX_HAS_BEEN_CONFIGURED"; then

    # Set screenshot destination folder to location within user’s subdirectory in Dropbox
    # TODO: This and other directory-creation functions should run only once per session, not every time the
    #       Hypervisor is restarted!
    set_screen_capture_destination_for_Dropbox_user     # scripts/settings/set_screen_capture_settings.sh

    # BetterTouchTool relies on Dropbox because that’s where its license file is stored
    conditionally_configure_bettertouchtool             # scripts/settings/set_bettertouchtool_settings.sh

    # Keyboard Maestro relies on Dropbox because that’s where its synced preferences are stored
    conditionally_configure_keyboard_maestro            # scripts/settings/interactive_configure_keyboard_maestro.sh

    # Alfred must be configured *after* Keyboard Maestro, because activating the Powerpack uses a custom Keyboard Maestro macro
    conditionally_interactive_configure_alfred          # scripts/settings/interactive_configure_alfred.sh

    # Downie must be configured *after* Keyboard Maestro, because activating the license uses a custom Keyboard Maestro macro
    conditionally_interactive_configure_Downie          # scripts/settings/interactive_configure_downie.sh

    # Installation of Witch preference pane relies on Dropbox as the source of the binary.
    # Installed for each user separately because Witch pref pane won’t launch automatically at login
    # when installed systemwide.
    conditionally_install_witch_prefpane_for_user       # scripts/installations/install_witch_prefpane.sh

    # Installation of Witch license files relies on Dropbox because that’s where its license files are stored
    conditionally_install_Witch_license_files           # scripts/settings/set_witch_settings.sh
    conditionally_interactive_enable_Witch              # scripts/settings/set_witch_settings.sh

    # HIARCS Chess Explorer Pro must be configured *after* Keyboard Maestro, because activating HIARCS’s license uses a
    # custom Keyboard Maestro macro
    conditionally_configure_hiarcs_ce_pro               # scripts/settings/set_hiarcs_ce_pro_settings.sh

    # Deploy wallpapers to each Space
    # Located here because these wallpapers are typically stored in Dropbox
    conditionally_set_wallpapers_for_all_spaces         # scripts/settings/set_wallpapers.sh

    # Configure SpaceJump to show name of each Mission Control Space
    # Located here because wallpaper collection stored in Dropbox is the source of Space names.
    conditionally_configure_spacejump                   # scripts/settings/set_spacejump_settings.sh

    # Importing bookmarks into browsers relies on bookmark files in Dropbox
    # conditionally_install_bookmarks_into_browsers     # scripts/installations/install_bookmarks_into_browsers.sh

    # conditionally_install_reference_copy_bookmarkbar_bookmarks # scripts/settings/set_bookmarkbar_settings.sh

    # Linkler bookmarks are stored in Dropbox
    conditionally_set_linkler_settings									# scripts/settings/set_linkler_settings.sh"

    # Create aliases in the Dock to the user’s chosen directories/files stored in designated directory
    conditionally_create_user_specified_Finder_alias_files_in_Dock_folder       # scripts/settings/alias_objects_to_Dock.sh

  else

    # If here, then both (a) user is not barebones but (b) user doesn’t use Dropbox. Therefore, make same
    # assignment of screen-capture destination as for a barebones user.
    set_screen_capture_destination_for_barebones_user

  fi

  conditionally_interactive_configure_Proton_Mail_Bridge       # scripts/settings/interactive_configure_proton_mail_bridge.sh

  conditionally_set_user_finder_sidebar_favorites              # scripts/settings/set_finder_sidebar_favorites.sh
  conditionally_set_user_notfinder_sidebar_favorites					 # scripts/settings/set_notfinder_settings.sh

  conditionally_set_apps_to_launch_at_login                    # scripts/settings/set_apps_to_launch_at_login.sh

  record_that_user_has_run_this_version_of_genomac_user        # genomac-shared/scripts/helpers-compliance.sh

  end_of_subdermis_cleanup

  report_end_phase_standard
}

function end_of_subdermis_cleanup() {
  report_start_phase_standard

  report "##########################################################################################"

  if ! test_genomac_user_state "$SESH_A_TASK_HAS_BEEN_DEFERRED"; then
    unmark_current_user_as_in_need_of_initial_config            # GenoMac-shared/scripts/helpers-state-xfer-btw-system-user.sh
    report "User “${USER}” has been marked as configured"
  else
    report_warning "User “${USER}” has NOT been marked as configured because at least one task has been deferred."
  fi

  display_users_to_be_initially_configured                      # GenoMac-shared/scripts/helpers-state-xfer-btw-system-user.sh

  # Report users that are behind the frontier of genomac-user
  output_compliance_status																			# GenoMac-shared/scripts/helpers-compliance.sh
}
