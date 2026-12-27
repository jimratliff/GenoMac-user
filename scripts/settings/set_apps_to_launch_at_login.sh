#!/usr/bin/env zsh


# set_apps_to_launch_at_login(): Declaratively ensure selected apps launch at user login via LaunchAgents.
#
# Policy:
# - One LaunchAgent plist per declared app (keyed by a stable name).
# - Plists are regenerated each run and replaced only if content changes.
# - LaunchAgent labels/filenames are namespaced by $GENOMAC_NAMESPACE (e.g., com.virtualperfection.genomac).
# - No launchctl calls are performed here (“disk only”): changes take effect on next login.
# - Any previously generated ${GENOMAC_NAMESPACE}.login.* plists that are no longer declared are removed.
#
# Naming (assuming $GENOMAC_NAMESPACE is com.virtualperfection.genomac):
#   File:  ~/Library/LaunchAgents/com.virtualperfection.genomac.login.<stable_name>.plist
#   Label: com.virtualperfection.genomac.login.<stable_name>
#
# Launch method per app:
# - bundle:<bundle_id>  -> /usr/bin/open -b <bundle_id>
# - path:<app_path>     -> /usr/bin/open -a <app_path>

set -euo pipefail

: "${GENOMAC_NAMESPACE:?❌ GENOMAC_NAMESPACE must be set (e.g., com.virtualperfection.genomac)}"

###############################################################################
# CONFIGURE THE LIST OF APPS TO LAUNCH AT LOGIN HERE!
#
# Notes:
# - Sync.com is appropriate for only some users and is not present here.
#   Use of the Sync app requires some manual intervention by the user in any case, during
#   which it’s likely that this app will be manually specified to launch at login.
#
# - The following apps *do* launch at user login, but aren’t handled here because they
# 	have their own login helper:
# 	- Dropbox:      "bundle:com.getdropbox.dropbox"
#
#   Specifically for SpaceJump, if you launch via launch agent, it displays a window every startup
#   that must be dismissed. Thus, we use a one-time interactive step to flip the launch-at-login switch.
#   - SpaceJump     "bundle:com.ideabridge.spacejump"
#
###############################################################################

# GENOMAC_LOGIN_APPS
# Declarative specification of apps to launch at login.
#
# Two alternative formats:
#   [stable_name]="bundle:<bundle_id>"
#   [stable_name]="path:<absolute_app_path>"
#
# The key (stable_name) is used to form the LaunchAgent label and filename:
#   ${GENOMAC_NAMESPACE}.login.<stable_name>
#
# The "bundle"/"path" value determines how the app is launched.
#

function populate_genomac_login_apps() {
  GENOMAC_LOGIN_APPS[alan]="bundle:${BUNDLE_ID_ALAN_APP}"

  # Alfred no longer appears to turn on its launch-on-login state, thus it is included here.
  GENOMAC_LOGIN_APPS[alfred]="bundle:${BUNDLE_ID_ALFRED}"

  GENOMAC_LOGIN_APPS[bettertouchtool]="bundle:${BUNDLE_ID_BETTERTOUCHTOOL}"

  GENOMAC_LOGIN_APPS[linkler]="bundle:${BUNDLE_ID_LINKLER}"

  # Keyboard Maestro uses a path-based launch because it is a nested app bundle; bundle-id unreliable at login
  GENOMAC_LOGIN_APPS[keyboard-maestro-engine]="path:/Applications/Keyboard Maestro.app/Contents/MacOS/Keyboard Maestro Engine.app"

  if test_genomac_user_state "$SESH_PROTON_DRIVE_USER_WANTS_IT"; then
    # Proton Drive is giving errors when trying to implement a request to set the launch-on-login switch.
    # Therefore I’m adding it as a launch agent.
    report_adjust_setting "Adding Proton Drive to list of apps to launch on login."
    GENOMAC_LOGIN_APPS[protondrive]="bundle:${BUNDLE_ID_PROTON_DRIVE}"
  else
    report "Skipping adding Proton Drive to list of apps to launch on login, because user doesn’t want Proton Drive."
  fi

  local app
  report "Here is the final set of key,value pairs in GENOMAC_LOGIN_APPS:"
  for app in "${(@ok)GENOMAC_LOGIN_APPS}"; do
    report "  [$app] = ${GENOMAC_LOGIN_APPS[$app]}"
  done
}

function conditionally_set_apps_to_launch_at_login() {
  report_start_phase_standard

  run_if_user_has_not_done \
    "$SESH_APPS_TO_LAUNCH_AT_LOGIN_HAVE_BEEN_SPECIFIED" \
    set_apps_to_launch_at_login \
    "Skipping specifications of apps to launch at login, because they’ve already been specified this session"

  report_end_phase_standard
}

function set_apps_to_launch_at_login() {
  # Dispatcher: installs all declared login agents (and prunes removed ones).
  # Expects:
  #   - GENOMAC_NAMESPACE
  #   - install_loginagent_file_if_changed <tmp_plist> <dst_plist>
  #   - print_loginagents_dir
  #   - prune_login_agents

  report_start_phase_standard
  report_action_taken "Set apps that should launch at login."

  # Zsh's dynamic scope lets the population and pruning helpers share this array.
  local -A GENOMAC_LOGIN_APPS=()
  populate_genomac_login_apps

  : "${GENOMAC_LOGIN_APPS:?GENOMAC_LOGIN_APPS must be set (assoc array)}"

  local name spec kind value label tmp_plist plist_path launch_target

  for name spec in ${(kv)GENOMAC_LOGIN_APPS}; do
    kind="${spec%%:*}"
    value="${spec#*:}"

    if [[ "$kind" != "bundle" && "$kind" != "path" ]]; then
      report_fail "Unknown launch spec kind: '$kind' in GENOMAC_LOGIN_APPS[$name]=$spec"
      return 1
    fi

    label="${GENOMAC_NAMESPACE}.login.${name}"
    plist_path="$(print_loginagents_dir)/${label}.plist"
    tmp_plist="$(mktemp "${TMPDIR:-/tmp}/genomac-loginagent.XXXXXX.plist")"

    if [[ "$kind" == "path" ]]; then
      write_loginagent_plist_to_tmp --by-path "$value" "$label" "$tmp_plist"
    else
      write_loginagent_plist_to_tmp "$value" "$label" "$tmp_plist"
    fi

    launch_target="$name ($kind: $value)"
    if install_loginagent_file_if_changed "$tmp_plist" "$plist_path"; then
      report_action_taken "Installed login LaunchAgent for $launch_target at «$plist_path»"
    elif [[ $? -eq 1 ]]; then
      report_action_taken "Retained unchanged login LaunchAgent for $launch_target at «$plist_path»"
      rm -f "$tmp_plist" 2>/dev/null || true
    else
      report_fail "Could not install login LaunchAgent for $launch_target at «$plist_path»"
      rm -f "$tmp_plist" 2>/dev/null || true
      return 1
    fi
  done

  prune_login_agents

  report_end_phase_standard

}

function print_loginagents_dir() {
  echo "$HOME/Library/LaunchAgents"
}

function write_loginagent_plist_to_tmp() {
  # Helper: generate a LaunchAgent plist that runs `open` either
  # (a) by bundle id (default) or
  # (b) by app path (when called with --by-path).
  #
  # Usage:
  #   write_loginagent_plist_to_tmp <bundle_id> <label> <tmp_plist>
  #   write_loginagent_plist_to_tmp --by-path <app_path> <label> <tmp_plist>
  local mode="bundle"

  # In shell functions, "flags" are just positional parameters ("$1", "$2", ...)
  # until you parse/shift them yourself.
  if [[ "${1:-}" == "--by-path" ]]; then
    mode="path"
    shift
  fi

  local target="${1:?missing bundle_id/path}"
  local label="${2:?missing label}"
  local tmp_plist="${3:?missing tmp_plist path}"

  local open_flag open_arg
  if [[ "$mode" == "path" ]]; then
    open_flag="-a"
    open_arg="$target"
  else
    open_flag="-b"
    open_arg="$target"
  fi

  cat >"$tmp_plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${label}</string>

  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/open</string>
    <string>${open_flag}</string>
    <string>${open_arg}</string>
  </array>

  <key>RunAtLoad</key>
  <true/>

  <key>LaunchOnlyOnce</key>
  <true/>
</dict>
</plist>
EOF
}

# Returns 0 if installed, 1 if unchanged, and 2 if installation failed.
function install_loginagent_file_if_changed() {
  local tmp_plist="$1"
  local dst_plist="$2"

  mkdir -p "${dst_plist:h}" || return 2

  if [[ -f "$dst_plist" ]] && cmp -s "$tmp_plist" "$dst_plist"; then
    return 1  # unchanged
  fi

  mv -f "$tmp_plist" "$dst_plist" || return 2
}

function prune_login_agents() {
  # Remove GenoMac-managed login agents that are no longer declared in
  # GENOMAC_LOGIN_APPS.
  emulate -L zsh
  setopt null_glob

  local dir prefix
  report_start_phase_standard

  dir="$(print_loginagents_dir)"
  prefix="${GENOMAC_NAMESPACE}.login."

  # Build a set of desired plist paths (based on GENOMAC_LOGIN_APPS keys).
  typeset -A desired_plist_paths
  local name desired_path
  for name in ${(k)GENOMAC_LOGIN_APPS}; do
    desired_path="${dir}/${GENOMAC_NAMESPACE}.login.${name}.plist"
    desired_plist_paths["$desired_path"]=1
  done

  local plist_path
  for plist_path in "$dir"/${prefix}*.plist; do
    # Skip if it's still desired.
    if [[ -n "${desired_plist_paths["$plist_path"]:-}" ]]; then
      continue
    fi

    report_action_taken "Removing from login items: «$plist_path»"
    rm -f "$plist_path"
  done

  report_end_phase_standard
}
