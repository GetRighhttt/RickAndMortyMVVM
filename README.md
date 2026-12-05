# Rick and Morty for iOS

A SwiftUI character and episode browser with searchable portraits, connected character profiles, and local bookmarks.

I started this companion to my Android Rick and Morty project to practice async networking. When I returned to it, I replaced the small character list with a portrait grid and added navigation between characters, episodes, seasons, and locations.

## Screenshots

| Characters | Character profile | Episode cast |
| :---: | :---: | :---: |
| <img src="docs/screenshots/characters-current.png" width="230" alt="Character portrait grid with search, gender filter, refresh, Directory, and Saved"> | <img src="docs/screenshots/profile-current.png" width="230" alt="Rick Sanchez profile with origin, last known location, and episode appearances"> | <img src="docs/screenshots/episode-current.png" width="230" alt="Pilot episode with its air date and character cast"> |

| Seasons | Location | Welcome |
| :---: | :---: | :---: |
| <img src="docs/screenshots/seasons-current.png" width="230" alt="Season directory with episode counts"> | <img src="docs/screenshots/location-current.png" width="230" alt="Citadel of Ricks location with type, dimension, and residents action"> | <img src="docs/screenshots/welcome-current.png" width="230" alt="Alien Morty welcome screen with local profile name entry"> |

The [previous character list](docs/screenshots/directory-before.png) records the earlier layout.

## Features

- Search characters by name, filter by gender, load more results, or refresh the current results.
- Open character profiles for status, first appearance, episode appearances by season, and known locations.
- Browse seasons and episodes from Directory, open an episode's cast, or browse a location's residents.
- Bookmark characters, swipe to remove with an undo option, or clear Saved after confirmation.
- Enter a local profile name on the welcome screen. The animated splash uses Alien Morty artwork and shows a static image when Reduce Motion is enabled.
- Share the app or sign out through the Directory menu. Links to YouTube, the show site, and Adult Swim move into that menu at accessibility text sizes.

## Architecture and technology

The app uses SwiftUI and MVVM. Views render state and handle navigation. Main-actor view models own character search, pagination, refresh, bookmarks, and episode and location loading states. Services use URLSession, async/await, and Codable models to request data from the Rick and Morty API.

Search waits briefly while typing and rejects outdated results. Pagination removes duplicate character IDs. Refresh keeps the existing characters visible if the request fails. `SavedCharacterStore` encodes bookmarked records into UserDefaults; the local profile name uses `@AppStorage`.

| Location | Responsibility |
| --- | --- |
| `RickAndMorty/RickAndMorty/View/` | Character grid, profiles, Saved, and catalogue screens |
| `RickAndMorty/RickAndMorty/ViewModel/` | Screen state, search, pagination, and bookmark actions |
| `RickAndMorty/RickAndMorty/Service/` | Character and catalogue requests, bookmark persistence |
| `RickAndMorty/RickAndMorty/Model/` | Character, filter, episode, and location models |

## Run locally

1. Clone `https://github.com/GetRighhttt/RickAndMortyMVVM.git`.
2. Open `RickAndMorty/RickAndMorty.xcodeproj` in Xcode.
3. Select the `RickAndMorty` scheme and an iPhone or iPad simulator running iOS 16.1 or later.
4. Run the app and enter a name to open Characters. Set your development team in Signing & Capabilities if using a physical device.

No API key is required. Internet access is needed for characters, portraits, episodes, and locations. The name is a local preference, not an online account. Signing out clears that name and returns to welcome; bookmarks remain in UserDefaults.
