# Rick and Morty for iOS

A SwiftUI companion to my Android Rick and Morty project. I started this app to practice async networking. The rebuild adds a searchable portrait grid, character profiles, and a local collection of bookmarks.

## Revisiting the app

I started with a list to practice SwiftUI and async networking. The rebuild makes the portraits easier to browse and gives seasons and episodes their own entry points.

| Previous directory | Portrait grid | Seasons |
| :---: | :---: | :---: |
| <img src="docs/screenshots/directory-before.png" width="230" alt="Original character list with small portraits"> | <img src="docs/screenshots/directory.png" width="230" alt="Two-column portrait grid with search, filters, and Saved"> | <img src="docs/screenshots/seasons.png" width="230" alt="Season navigation with episode counts"> |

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

Open `RickAndMorty/RickAndMorty.xcodeproj` and run the `RickAndMorty` scheme on an iPhone simulator.
