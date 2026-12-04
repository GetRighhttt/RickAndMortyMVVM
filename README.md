# Rick and Morty for iOS

A SwiftUI companion to my Android Rick and Morty project. I started this app to practice async networking. The rebuild adds a searchable cast directory, character profiles, and a local collection of bookmarks.

## Features

- Search by name, filter by gender, load more results, or refresh the current results.
- Open a character’s profile to see their status, origin, and last known location.
- Bookmark characters, swipe to remove a bookmark from Saved, or clear the collection after confirming. Undo is available after a swipe removal.
- Set a local profile name from the welcome screen. The profile menu offers sign-out, sharing, and links to Adult Swim and YouTube.

## Architecture

The app uses MVVM. SwiftUI views render state and handle navigation. `CharacterViewModel` owns directory loading, search, and pagination. `SavedCharactersViewModel` owns bookmark changes and Undo. `CharacterService` calls the API, and `SavedCharacterStore` serializes bookmarks to UserDefaults.

## Run locally

Open `RickAndMorty/RickAndMorty.xcodeproj` and run the `RickAndMorty` scheme on an iPhone simulator.
