#!/usr/bin/env zsh

# Establishes values for environment variables used exclusively by GenoMac-user
#
# Intended to be sourced by scripts/0_initialize_me_first.sh
#
# Assumes that export_and_report() has already been made available
#
# See also environment_variables_for_state_enums_script.sh

############### Set verbosity of reporting
GENOMAC_VERBOSE="true"

#############################################
#                  Fallbacks when run before dotfiles have been stowed
: "${XDG_CONFIG_HOME:=$HOME/.config}"

#############################################
#                  Aliases to intra-repository hierarchical structures
#
############### Local directory into which the GenoMac-user repo is cloned
# ~/.genomac-user
# Defined in GenoMac-shared/scripts/assign_common_environment_variables.sh
# GENOMAC_USER_LOCAL_DIRECTORY="$HOME/.genomac-user"

############### ~/.genomac-user/resources
# Local directory that holds resources (files or folders) needed for particular
# operations by GenoMac-user, typically personalized resources that are not shell scripts
# and not otherwise available online
GMU_RESOURCES="${GENOMAC_USER_LOCAL_DIRECTORY}/resources"

# Specify the local directory that holds documentation files to display to the executing user
# ~/.genomac-user/resources/docs_to_display_to_user
GMU_DOCS_TO_DISPLAY="${GMU_RESOURCES}/docs_to_display_to_user"

# Specify the local directory that holds keybindings for Elmedia Video Player
ELMEDIA_CONFIG_FILES="${GMU_RESOURCES}/elmedia_video_player"

# Specify the local directory that holds keybindings for Elmedia Video Player
ELMEDIA_KEYBINDINGS="${ELMEDIA_CONFIG_FILES}/keyBindings.plist"

# Specify the local directory that holds config files for NotFinder
NOTFINDER_RESOURCE_DIRECTORY="${GMU_RESOURCES}/NotFinder"

# Specify the local directory that holds files intended to be copied elsewhere
# ~/.genomac-user/resources/files_to_be_copied_elsewhere
GMU_FILES_TO_COPY_ELSEWHERE="${GMU_RESOURCES}/files_to_be_copied_elsewhere"

# Specify the local directory that holds image-file resources
# ~/.genomac-user/resources/images
GMU_IMAGES="${GMU_RESOURCES}/images"

# Specify the local directory that holds avatar image-file resources
# ~/.genomac-user/resources/images/avatars
GMU_AVATARS="${GMU_IMAGES}/avatars"

# Specify the local directory that holds wallpaper image-file resources
# ~/.genomac-user/resources/images/wallpapers
GMU_WALLPAPERS="${GMU_IMAGES}/wallpapers"
GMU_WALLPAPER_CONFIGURER="${GMU_WALLPAPERS}/user_configurer_wallpaper.jpg"
GMU_WALLPAPER_SWITCHER="${GMU_WALLPAPERS}/switcher_wallpaper.jpg"

# Specify the local .toml file that holds the declarative specification for ChatGPT preferences
GMU_CHATGPT_TOML="${GMU_RESOURCES}/chatgpt_toml/chatgpt-desired.toml"

############### ~/.genomac-user/scripts
# - Local directory that holds scripts: ~/.genomac-user/scripts
GMU_SCRIPTS="${GENOMAC_USER_LOCAL_DIRECTORY}/scripts"

# ~/.genomac-user/scripts/hypervisor
# - Local subdirectory of GMU_SCRIPTS that holds scripts specific to Hypervisor
GMU_HYPERVISOR_SCRIPTS="${GMU_SCRIPTS}/hypervisor"

# ~/.genomac-user/scripts/installations
# - Local subdirectory of GMU_SCRIPTS that holds scripts specific to installations
GMU_INSTALLATION_SCRIPTS="${GMU_SCRIPTS}/installations"

# ~/.genomac-user/scripts/migrations
# - Local subdirectory of GMU_SCRIPTS that holds scripts specific to migrations
GMU_MIGRATION_SCRIPTS="${GMU_SCRIPTS}/migrations"

# scripts/migration_scripts/2026_10_19_2152_delete_GraphicConverter_preference_domain.sh

# ~/.genomac-user/scripts/settings
GMU_SETTINGS_SCRIPTS="${GMU_SCRIPTS}/settings"

# ~/.genomac-user/scripts/utilities
# Holds narrowly focused scripts to be individually accessed by `just` recipes
GMU_UTILITY_SCRIPTS="${GMU_SCRIPTS}/utilities"

############### ~/.genomac-user/stow_directory
# Specify the local directory that is the “stow directory” that GNU Stow uses as
# both (a) the raw dotfiles representing various configurations and (b) the
# structural template defining where each symlink should reside in the user’s
# $HOME directory.
GMU_STOW_DIR="${GENOMAC_USER_LOCAL_DIRECTORY}/stow_directory"

############### ~/.genomac-user/python
# - Local directory that holds Python scripts: ~/.genomac-user/python
GMU_PYTHON="${GENOMAC_USER_LOCAL_DIRECTORY}/python"

#############################################
#                  Aliases to directories OUTSIDE of the local repo clone

# ~/.codex  ChatGPT/Codex configuration directory
CODEX_CONFIG_DIRECTORY="$HOME/.codex"

# ~/.config/genomac-user
GENOMAC_USER_CONFIG="${XDG_CONFIG_HOME}/genomac-user"

# ~/.config/genomac-user/git/gitconfig-personal
# Holds user-specific overrides to the git/config managed by GNU Stow at:
# stow_directory/git/.config/git/config
GENOMAC_USER_GITCONFIG_OVERRIDE="${GENOMAC_USER_CONFIG}/git/gitconfig-personal"

# TODO: GENOMAC_USER_AUXILIARY_DIRECTORY appears never to be used
# ~/.genomac-user-auxiliary
# The GenoMac-user auxiliary directory lives outside the cloned repo to provide a home
# for files that should not show up as uncommitted changes to GenoMac-user itself
GENOMAC_USER_AUXILIARY_DIRECTORY="${GENOMAC_USER_LOCAL_DIRECTORY}-auxiliary"

# ~/.genomac-user-auxiliary/gitconfig
# WARNING: I commented out the following because it’s mistaken. The lhs should be a different name!
#GENOMAC_USER_AUXILIARY_DIRECTORY="${GENOMAC_USER_AUXILIARY_DIRECTORY}/gitconfig"

# HINT: GENOMAC_USER_LOCAL_DIRECTORY="$HOME/.genomac-user"
FINDER_SIDEBAR_ALIASES_FOLDER="${GENOMAC_USER_LOCAL_DIRECTORY}-finder-sidebar-aliases"

# ~/.genomac-detective
# Specify the local directory into which the diff results of defaults_detective
# investigations will be saved.
GMU_LOCAL_DEFAULTS_DETECTIVE_RESULTS="$HOME/genomac-detective"

# Specify the local directory in which preferences and other files shared across users are stored
# These may contain secrets, so this directory is NOT within a repo
# E.g., this would be within each user’s Dropbox directory.
# HINT: LOCAL_DROPBOX_DIRECTORY="$HOME/Library/CloudStorage/Dropbox"
# HINT: GENOMAC_USER_SHARED_PREFERENCES_DIRECTORY="${LOCAL_DROPBOX_DIRECTORY}/Preferences_common"

############### Destinations within the user’s home directory

# Specify the file name of the BetterTouchTool (BTT) preset to be auto-loaded at BTT startup
#
# TODO: Only GENOMAC_USER_BTT_AUTOLOAD_PRESET_PATH is actually used.
#       The other two are intermediate values that don’t need to be exported.
GENOMAC_USER_BTT_AUTOLOAD_PRESET_FILENAME="Default_preset.json"
GENOMAC_USER_BTT_AUTOLOAD_PRESET_DIRECTORY="$HOME/.config/BetterTouchTool"
GENOMAC_USER_BTT_AUTOLOAD_PRESET_PATH="${GENOMAC_USER_BTT_AUTOLOAD_PRESET_DIRECTORY}/${GENOMAC_USER_BTT_AUTOLOAD_PRESET_FILENAME}"

USER_PREFPANE_DIRECTORY="$HOME/Library/PreferencePanes"
WITCH_PREFPANE_NAME="Witch.prefPane"
WITCH_PATH_TO_USER_PREFPANE="${USER_PREFPANE_DIRECTORY}/${WITCH_PREFPANE_NAME}"

CHROME_DEFAULT_PROFILE_DIRECTORY="$HOME/Library/Application Support/Google/Chrome/Default"
HELIUM_DEFAULT_PROFILE_DIRECTORY="$HOME/Library/Application Support/net.imput.helium/Default"

NOTFINDER_PREFS_DIRECTORY="$HOME/Library/Application Support/NotFinder"

### Locations within $HOME/Documents

# Directory for aliases to be referenced from the Dock
DIRECTORY_OF_ALIASES_FOR_DOCK="$HOME/Documents/Aliases_for_Dock"

# Directory to be destination for Downie downloads
DIRECTORY_FOR_DOWNIE_DOWNLOADS="$HOME/Documents/Downie_downloads"

# Directory to be destination for Elmedia Player screen captures
DIRECTORY_FOR_ELMEDIA_SCREEN_CAPTURES="$HOME/Documents/Elmedia_Player_screen_captures"

# Obsidian-vault(s) directory
USER_LOCAL_OBSIDIAN_VAULTS_DIRECTORY="$HOME/Documents/Obsidian_vaults"

# Repositories directory
# HINT: USER_LOCAL_REPOSITORY_DIRECTORY="$HOME/Repositories"

########## Destinations within the Dropbox directory

##### Destinations within the cross-user common-preferences subdirectory of the Dropbox directory
# HINT: GENOMAC_USER_SHARED_PREFERENCES_DIRECTORY="${LOCAL_DROPBOX_DIRECTORY}/Preferences_common"

ALFRED_PREFERENCES_DIRECTORY="$GENOMAC_USER_SHARED_PREFERENCES_DIRECTORY/Alfred_preferences"

SPACEJUMP_LICENSE_KEY_FILE="$GENOMAC_USER_SHARED_PREFERENCES_DIRECTORY/SpaceJump/License_key/SpaceJump_license_key.txt"

##### Destinations within the user’s user-specific subdirectory of the user’s Dropbox directory
USER_SUBDIRECTORY_OF_DROPBOX="${LOCAL_DROPBOX_DIRECTORY}/Users/${USER}"

# Dropbox/Prefs
USER_SPECIFIC_PREFS_DIRECTORY="${USER_SUBDIRECTORY_OF_DROPBOX}/Prefs"

# Dropbox/Prefs/Bookmarks
USER_SPECIFIC_BOOKMARKS_DIRECTORY="${USER_SPECIFIC_PREFS_DIRECTORY}/Bookmarks"

USER_SPECIFIC_LINKLER_DIRECTORY="$USER_SPECIFIC_BOOKMARKS_DIRECTORY/Linkler"

# USER_SPECIFIC_BOOKMARKBAR_BOOKMARKS_DIRECTORY="$USER_SPECIFIC_BOOKMARKS_DIRECTORY/BookmarkBar_bookmarks"
# BOOKMARKBAR_REFERENCE_BOOKMARKS_FILENAME="BookmarkBar Backup.json"
# BOOKMARKBAR_REFERENCE_BOOKMARKS_SOURCE="$USER_SPECIFIC_BOOKMARKBAR_BOOKMARKS_DIRECTORY/$BOOKMARKBAR_REFERENCE_BOOKMARKS_FILENAME"

# BOOKMARKBAR_PREFS_BOOKMARKS_DIRECTORY="$HOME/Library/Containers/org.ottomobile.bookmarkbar/Data/Library/Application Support/BookmarkBar"
# BOOKMARKBAR_PREFS_BOOKMARKS_FILENAME="bookmarks.json"
# BOOKMARKBAR_PREFS_BOOKMARKS_BACKUP_FILENAME="bookmarks.backup.json"
# BOOKMARKBAR_BOOKMARKS_DESTINATION="$BOOKMARKBAR_PREFS_BOOKMARKS_DIRECTORY/$BOOKMARKBAR_PREFS_BOOKMARKS_FILENAME"
# BOOKMARKBAR_BOOKMARKS_BACKUP_DESTINATION="$BOOKMARKBAR_PREFS_BOOKMARKS_DIRECTORY/$BOOKMARKBAR_PREFS_BOOKMARKS_BACKUP_FILENAME"


# USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY="${USER_SPECIFIC_BOOKMARKS_DIRECTORY}/Bookmarks_to_restore"
# CHROME_USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY="${USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY}/Chrome"
# HELIUM_USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY="${USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY}/Helium"
# WATERFOX_USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY="${USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY}/Waterfox"

# Dropbox/Prefs/Meta
USER_SPECIFIC_META_DIRECTORY="${USER_SPECIFIC_PREFS_DIRECTORY}/Meta"

USER_SPECIFIC_OBJECTS_TO_ALIAS_TO_THE_DOCK_FILENAME="objects_to_alias_to_the_Dock.jsonl"
USER_SPECIFIC_OBJECTS_TO_ALIAS_TO_THE_DOCK_FILE="${USER_SPECIFIC_META_DIRECTORY}/${USER_SPECIFIC_OBJECTS_TO_ALIAS_TO_THE_DOCK_FILENAME}"

USER_SPECIFIC_FINDER_SIDEBAR_FAVORITES_FILENAME="finder_sidebar_favorites_name_path_pairs.jsonl"
USER_SPECIFIC_FINDER_SIDEBAR_FAVORITES_FILE="${USER_SPECIFIC_META_DIRECTORY}/${USER_SPECIFIC_FINDER_SIDEBAR_FAVORITES_FILENAME}"

INTERNET_ACCOUNTS_MARKDOWN_PAGE_FILENAME="Internet_Accounts_how_to_configure_accounts.md"
USER_SPECIFIC_INTERNET_ACCOUNTS_SPECIFICATIONS_FILE="${USER_SPECIFIC_META_DIRECTORY}/${INTERNET_ACCOUNTS_MARKDOWN_PAGE_FILENAME}"

PROTON_DRIVE_SPECIFICATION_MARKDOWN_PAGE_FILENAME="Proton_Drive_how_to_configure.md"
USER_SPECIFIC_PROTON_DRIVE_SPECIFICATIONS_FILE="${USER_SPECIFIC_META_DIRECTORY}/${PROTON_DRIVE_SPECIFICATION_MARKDOWN_PAGE_FILENAME}"

# Dropbox/Prefs/Mission_Control_wallpapers
USER_WALLPAPER_DIRECTORY="${USER_SPECIFIC_PREFS_DIRECTORY}/Mission_Control_wallpapers"

# Screenshots directories
USER_SCREENSHOT_DESTINATION_DIRECTORY_BAREBONES="$HOME/Screenshots"
USER_SCREENSHOT_DESTINATION_DIRECTORY_DROPBOX_USER="${USER_SUBDIRECTORY_OF_DROPBOX}/Screenshots"


############### Environment variables to support the Hypervisor

GMU_HYPERVISOR_MAKE_COMMAND_STRING="just run-hypervisor"
GMU_HYPERVISOR_HOW_TO_RESTART_STRING="To get back into the groove at any time, just re-execute ${GMU_HYPERVISOR_MAKE_COMMAND_STRING}${NEWLINE}and we’ll pick up where we left off."

# Environment variable specifies the packages for which dotfiles will be stowed.
GMU_ARRAY_OF_PACKAGES_TO_STOW_DOTFILES=("1password" "BetterTouchTool" "git" "ssh" "starship" "stow" "zed" "zsh")

# Establish symbolic names for modifier keys
SHIFT_CHAR=$'\u21e7'     # ⇧
CONTROL_CHAR=$'\u2303'   # ⌃
OPTION_CHAR=$'\u2325'    # ⌥
COMMAND_CHAR=$'\u2318'   # ⌘
META_MODIFIER_CHARS="${CONTROL_CHAR}${OPTION_CHAR}${COMMAND_CHAR}"
MODIFIERS_KEYBOARD_NAVIGATION="${SHIFT_CHAR}${OPTION_CHAR}${COMMAND_CHAR}"

FINDER_SIDEBAR_FAVORITES_BAREBONES=(
  "[\"🪚 Applications\", \"/Applications\"]"
  "[\"🛠️ Utilities\", \"/Applications/Utilities\"]"
  "[\"🏠 $USER\", \"~\"]"
  "[\"Library\", \"~/Library\"]"
  "[\"🔻 Downloads\", \"~/Downloads\"]"
)

############### States related to features of macOS
MAXIMUM_NUMBER_OF_MISSION_CONTROL_SPACES=16
