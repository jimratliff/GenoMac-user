# Managing web bookmarks

> [!TIP]
> - scripts/settings/set_bookmarkbar_settings.sh
>   - PERM_BOOKMARKBAR_BOOKMARKS_WERE_COPIED_DROPBOX_TO_LIBRARY
>   - BOOKMARKBAR_REFERENCE_BOOKMARKS_SOURCE
>   - BOOKMARKBAR_PREFS_BOOKMARKS_DIRECTORY
>   - BOOKMARKBAR_BOOKMARKS_DESTINATION
> - scripts/installations/install_bookmarks_into_browsers.sh
>   - PERM_WATERFOX_BOOKMARKS_HAVE_BEEN_RESTORED
>     - $GMU_DOCS_TO_DISPLAY}/Waterfox_how_to_restore_bookmarks.md
>     - WATERFOX_USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY
>   - PERM_HELIUM_BOOKMARKS_HAVE_BEEN_INSTALLED
>     - HELIUM_USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY
>     - HELIUM_DEFAULT_PROFILE_DIRECTORY
>   - PERM_CHROME_BOOKMARKS_HAVE_BEEN_INSTALLED
>     - CHROME_USER_SPECIFIC_BOOKMARKS_TO_RESTORE_DIRECTORY
>     - CHROME_DEFAULT_PROFILE_DIRECTORY

## Status

Currently (e.g., 12/8/2026), Project GenoMac configures web bookmarks for a user through the following mechanisms
- Browser-agnostically via BookmarkBar.app
- Browser-specifically
	- Gecko browsers via interactive guidance
		- Waterfox
	- Chromium browsers via programmatic installation[^INSTALL_BOOKMARKS_INTO_CHROMIUM_BROWSERS]
		- Helium
		- Chrome

[^INSTALL_BOOKMARKS_INTO_CHROMIUM_BROWSERS]: See function `install_bookmarks_into_Chromium_browser` in `scripts/installations/install_bookmarks_into_browsers.sh`.

In all cases, the source(s) for web bookmarks are stored in Dropbox. See “[Assumed structure of Dropbox directory](https://github.com/jimratliff/GenoMac-user/blob/main/docs/Assumed_structure_of_Dropbox_directory.md).”
