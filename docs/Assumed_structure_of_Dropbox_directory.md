# Assumed structure of Dropbox directory

Some components of GenoMac-user assume that user has a Dropbox directory that satisfies certain requirements.

In at least many cases, Dropbox is used to store items that (a) are not secret in the sense of a password but (b) are (1) too sensitive or (2) too large (e.g., a binary) to be stored in a public repository

At a high level, note that, for any particular user, there are two key directories:
- `Dropbox/Preferences_common`, containing files and information not specific to any user
- `Dropbox/Users/*my_user_short_name*`, containing files/information specific to that user

The below tree diagram indicates only those elements that are recognized by GenoMac-user. The tree is not meant to exclude the existence of other elements.[^OMNIOUTLINER_IN_DROPBOX_NOT_USED]

[^OMNIOUTLINER_IN_DROPBOX_NOT_USED]: Note that the actual `Dropbox/Preferences_common` directory contains (though it isn’t shown below) the immediate subdirectory `OmniOutliner_Jim's_default_document`, which contains a copy of `_JDR_OmniOutliner_Template`. This is *not* the copy that is installed by the function `set_omnioutliner_settings`. That function installs the copy at `GenoMac-user/resources/omnioutliner/_JDR_OmniOutliner_Template.oo3template`, i.e., that is found in the GenoMac-user repo itself, not in the user’s Dropbox. This OmniOutliner template isn’t deemed sensitive enough to require installing from Dropbox.

- Dropbox
  - ScanSnap_inbox/[^SCANSNAP]
  - Preferences_common/
    - Alfred_preferences/
      - Alfred_5_preferences/[^ALFRED_PREFS]
        - Alfred.alfredpreferences
    - BetterTouchTool/
      - LICENSE/
        - bettertouchtool.bttlicense[^BTT_LICENSE_COPIED_AUTOMAGICALLY]
    - Bookmarks
	    - Linkler[^PREFERENCES_COMMON_LINKLER_NOT_DEFINED_PROJECT_GENOMAC]
					- Common_bookmark_collections
						- 🤖 Cyber.md
						- 🔥 Hot.md
						- …
    - Keyboard_Maestro/
      - Keyboard Maestro Macros.kmsync[^KM_PREF_SYNCING_ENABLED_AUTOMATICALLY]
    - Sidebar_dividers/[^SIDEBAR_DIVIDERS_NOT_USED_BY_GENOMAC_USER]
      - ----------1
      - ----------2
      - ----------3
      - …
    - SpaceJump/
      - License_key/
        - SpaceJump_license_key.txt[^SPACEJUMP_LICENSE_ACTIVATION]
    - Witch/
      - LICENSE/
        - Files_to_transfer/
          - *This directory must contain the one or more Many Tricks license files*[^WHERE_WITCH_LICENSE_FILES_ARE_FOUND]
          - Jim Ratliff 1.witchlicense
          - Jim Ratliff.witchlicense
          - Jim Ratliff.witchupgradelicense
  - Users/
    - $USER/
      - Prefs/
        - Bookmarks/
          - Linkler[^LINKLER_DIRECTORY]
	          - ⚡️ Quick Links.md
	          - 0_Linkler_list_of_subscriptions.jsonl
        - Meta
          - finder_sidebar_favorites_name_path_pairs.jsonl[^FINDER_SIDEBAR_FAVORITES]
          - Internet_Accounts_how_to_configure_accounts.md[^INTERNET_ACCOUNTS_FILE_IS_OPTIONAL]
        - Mission_Control_wallpapers[^ABOUT_WALLPAPERS]
          - 1_Project_1
            - some_wallpaper_image_file.heic
          - 2_Project_2
            - some_other_wallpaper_image_file.jpg
            - this_wallpaper_image_file_is_ignored_because_it's_not_alphabetically_first_within_its_directory.jpg
          - 3_Project_3.png
          - …
          - 16_Project_16
            - some_other_wallpaper_image_file.webp
      - Screenshots[^SCREENSHOT_DESTINATION_FOR_DROPBOX_USERS]

[^SCANSNAP]: This directory receives OCR-ed scans from a ScanSnap scanner. Its existence is assumed by GenoMac-user only in the sense that GenoMac-user creates a Finder sidebar Favorite for this directory and that process requires that the directory exists (because a Finder alias file is made that points at the directory).

[^ALFRED_PREFS]: During the interactive configuration of Alfred, in the later portion devoted to configuring syncing of preferences, the Hypervisor reveals the `…Dropbox/Preferences_common/Alfred_preferences` directory. You will then drag the `Alfred_5_preferences` folder icon into the Open File dialog box in the Alfred preferences window.

[^BTT_LICENSE_COPIED_AUTOMAGICALLY]: The BetterTouchTool license file is copied from its Dropbox location to `$HOME/Library/Application Support/BetterTouchTool` by the function `install_btt_license_file`.

[^PREFERENCES_COMMON_LINKLER_NOT_DEFINED_PROJECT_GENOMAC]: This directory is *not* defined by any shell variable in genomac-user. It is merely a conventional location for all users to find common bookmark assets to which to “subscribe” with Linkler. This path typically *is* referenced by each user’s `~/…/Dropbox/Users/$USER/Prefs/Bookmarks/Linkler/0_Linkler_list_of_subscriptions.jsonl` list of Linkler subscriptions.

[^KM_PREF_SYNCING_ENABLED_AUTOMATICALLY]: The syncing of this Keyboard Maestro macro file is enabled automatically by the function `enable_keyboard_maestro_macro_syncing`.

[^SIDEBAR_DIVIDERS_NOT_USED_BY_GENOMAC_USER]: Although these Finder sidebar divider files are listed here, nothing about GenoMac-user actually requires that they exist. Their presence is more of a useful convention. The directory Sidebar_dividers contains multiple instances or nearly identical files whose filenames are intended to serve as occupants of the Finder sidebar that serve merely as separators between groups of other sidebar occupants. Each file’s name is of the form: ten hyphens followed by one or two digit number. The number is unique within the set, allowing all instances to coexist within a single directory. The unique number also allow them to be distinguishable, so it is clear what the next divider should be when an additional new one is needed.

[^SPACEJUMP_LICENSE_ACTIVATION]: During the activation of the license for SpaceJump, the function `get_license_key_for_spacejump` reads `SpaceJump_license_key.txt` to find the license key on the first line that is neither (a) a comment (begins with '#') nor (b) blank. The function `activate_spacejump_license` then writes the license key to SpaceJump’s .plist.

[^WHERE_WITCH_LICENSE_FILES_ARE_FOUND]: You can find your Many Tricks license files at: «~/Library/Application Support/Many Tricks/Licenses». See also “[FAQ: How do I copy my licenses to another computer?](https://manytricks.com/osticket/kb/faq.php?id=2

[^LINKLER_DIRECTORY]: This is the directory in which Linkler.app looks for `0_Linkler_list_of_subscriptions.jsonl`, which defines the Linkler bookmark collections to which the user subscribes. This directory is directly managed by Linkler.app. In the simplest case, the user would never look here. However, as with Project GenoMac, the user’s bookmarks can be preconfigured by populating `0_Linkler_list_of_subscriptions.jsonl` here. (`⚡️ Quick Links.md` also resides here, as is fully managed by Linkler.app.) Any user-created and/or user-specific bookmark collections will also reside here.

[^FINDER_SIDEBAR_FAVORITES]: This JSON lines file is optional. When it exists, it contains (name, path) pairs of items to install in the user’s Finder’s sidebar Favorites. When at least one pair exists, all existing Favorites are removed and replaced with the items specified in this file. NOTE: macOS appears to ignore the `name` component and instead conditionally uses the item’s actual filename from its path.

[^INTERNET_ACCOUNTS_FILE_IS_OPTIONAL]: The Markdown file `Internet_Accounts_how_to_configure_accounts.md` is optional. If present (with precisely this name and location), the function `interactive_configure_internet_accounts` will display this file to the user. If absent, this function will instead display a generic Markdown file not specific to any user: `GenoMac-user/resources/docs_to_display_to_user/Internet_Accounts_how_to_configure_accounts.md`

[^ABOUT_WALLPAPERS]: The `Mission_Control_wallpapers` directory is expected for every user that has (or inherits from its user class) the user attribute 'wallpapers'. (This typically excludes USER_CONFIGURER and USER_SWITCHER and other Superintendent user-class users.) The function `set_wallpapers_for_all_spaces` expects to find, for every number 1, …, 16, *either* (a) a wallpaper-image file or (b) a directory whose name begins with either 'n_' or 'mn_' followed by one or more characters (not including the file extension, when an image file). The leading number identifies the Space number. The non-extension text after the initial underscore is used for name of the Space, as displayed by SpaceJump, via the function `specify_Space_names_in_SpaceJump`. (Any embedded underscores in the name text string are replaced by spaces.) When a directory, rather than a wallpaper-image file is found, `set_wallpapers_for_all_spaces` then looks inside the directory and picks the alphabetically first wallpaper-image file. (A valid extension for a wallpaper is either `jpeg`, `jpg`, `heic`, `tiff`, or `webp`. See the function `extension_is_valid_wallpaper_image_type`.)

[^SCREENSHOT_DESTINATION_FOR_DROPBOX_USERS]: This is the destination for screenshots for Dropbox users, as set by the function `set_screen_capture_destination_for_Dropbox_user`.
