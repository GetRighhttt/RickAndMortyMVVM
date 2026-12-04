# Rick and Morty for iOS

A SwiftUI companion to my Android Rick and Morty project. I started this app to practice async networking. The rebuild adds a searchable portrait grid, character profiles, and a local collection of bookmarks.

## Screenshots

Current character browsing and related screens:

| Characters | Character profile | Episode cast |
| :---: | :---: | :---: |
| <img src="docs/screenshots/characters-current.png" width="230" alt="Current character grid with Directory, search, gender filter, refresh, and Saved controls"> | <img src="docs/screenshots/profile-current.png" width="230" alt="Rick Sanchez profile with origin, last known location, and episode appearances"> | <img src="docs/screenshots/episode-current.png" width="230" alt="Pilot episode with its air date and character cast"> |

| Seasons | Location | Welcome |
| :---: | :---: | :---: |
| <img src="docs/screenshots/seasons-current.png" width="230" alt="Season directory with episode counts"> | <img src="docs/screenshots/location-current.png" width="230" alt="Citadel of Ricks location sheet with type, dimension, and Browse residents"> | <img src="docs/screenshots/welcome-current.png" width="230" alt="Alien Morty welcome screen with local profile name entry"> |

## Revisiting the app

I started with a list to practice SwiftUI and async networking. The rebuild makes the portraits easier to browse and gives seasons and episodes their own entry points.

The [previous character list](docs/screenshots/directory-before.png) used small portraits. The current grid gives artwork more room, and profiles connect characters to episodes and locations.

## Features

- Search by name, filter by gender, load more results, or refresh the current results.
- Open a character’s profile to see their status and first appearance. Browse appearances by season, open an episode’s cast, or open a known location to see its dimension and residents.
- Bookmark characters, swipe to remove a bookmark from Saved, or clear the collection after confirming. Undo is available after a swipe removal.
- Open Directory from Characters to browse seasons or jump straight to the episode list. Open Saved from the bookmark in the toolbar.
- The splash and welcome screen use the [Alien Morty portrait from the Rick and Morty API](https://rickandmortyapi.com/api/character/14). The splash appears on a fresh launch and uses a static image when Reduce Motion is enabled.
- Set a local profile name from the welcome screen. Share the app or sign out from the Directory menu. The directory footer links to YouTube, the show site, and Adult Swim’s video page. At accessibility text sizes, these links move to the Directory menu.

## Architecture

The app uses MVVM. SwiftUI views render state and handle navigation. View models own directory loading, search, pagination, bookmarks, and the episode and location screens’ loading states. Services fetch the directory and related records. `SavedCharacterStore` serializes bookmarks to UserDefaults.

## Run locally

Open `RickAndMorty/RickAndMorty.xcodeproj` and run the `RickAndMorty` scheme on an iPhone or iPad simulator running iOS 16.1 or later. Enter a name on the first launch to open Characters. The name is stored locally; this is not an account or online sign-in.

An internet connection is needed to load characters, portraits, episodes, and locations from the Rick and Morty API. No API key is required. Bookmarks and the profile name are stored in UserDefaults. Signing out clears the profile name and returns to welcome; it does not clear bookmarks.
