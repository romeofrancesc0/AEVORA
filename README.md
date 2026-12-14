# AEVORA

AEVORA is an iPhone app for tourists in Las Palmas de Gran Canaria. It is a university project by Francesco and Marko, written in Swift and SwiftUI with no third-party packages.

| Tab | What it does |
|---|---|
| Map | Apple Maps view that opens on your position (on Plaza de España if the position is not available), with a few places picked by us. The search bar looks for places in the part of the map you are looking at. Tapping a place opens a card with its category and address. For our places the card has a short description and can be pulled up for a longer one. A place can be saved to one of your collections from the card. |
| Collection | Your own lists of places, each with a name, an icon and an optional cover photo, saved on the device. The place page shows the description of our places. |
| Assistant | Chat with an AI assistant for tourists, answered by a language model running on Francesco's PC, with ready-made questions and a history of conversations. |
| Profile | App language, appearance (light or dark mode and three color themes, Volcano by default), About and the privacy policy. |

The app is in English and can be switched in Profile to Italian, French, Croatian, German or Spanish.

## Team and contributions

Group name: **AEVORA'S TEAM**. Each of us owns two tabs and reviews the pull requests of the other.

**Francesco Romeo**
- Collection: collections of saved places, cover photos, category filter and the place page.
- Assistant: chat screen, ready-made questions, voice dictation, session history and the connection to the language model on the PC (Ollama through Tailscale).
- Shared: the three color themes, the shared design system and its use in every tab, the app icon and the launch intro, the unit test target and the first tests.
- Map, agreed with Marko and reviewed by him: the catalog of our 18 places with their descriptions, the featured places on the map, saving a place to a collection, opening the map on the user's position and the longer place description.

**Marko Jelčić**
- Map: the place search bar and its results, the place details card and opening the card when tapping any place on the map.
- Profile: the settings screen, About, appearance (mode and theme), the language picker and the privacy policy.
- Shared: the String Catalog in the five languages, showing the whole app in the chosen language, and the first README.

## Build and run

Requires Xcode 27 and iOS 17 or newer. Open `AEVORA.xcodeproj`, choose an iPhone simulator and press Run, or:

```bash
xcodebuild -project AEVORA.xcodeproj -scheme AEVORA -destination 'generic/platform=iOS Simulator' build
```

No setup or keys are needed to build and run. Only the real assistant needs a local file (see Notes).

To run the automatic tests, press Product > Test in Xcode, or:

```bash
xcodebuild -project AEVORA.xcodeproj -scheme AEVORA -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## Notes

- The code follows MVVM: views in `Views/`, one view model per screen in `ViewModels/`, and services behind protocols in `Services/`.
- The assistant runs on Francesco's PC with Ollama, reached through Tailscale. To use it, copy `AEVORA/Services/Assistant/AssistantConnection.example.json` to `AEVORA/Resources/SecretsAssistant.json` and fill in the address and the model. Git ignores that file. The iPhone or simulator must be in the same Tailscale network, and the PC must be on.
- Without that file, or when the PC cannot be reached, the app keeps working: it answers with a fixed sample reply, or shows that the assistant is not available.
- The map asks for your position only while the app is in use.
- Tests are in `AEVORATests/` and use fakes instead of the real storage, location and search.
- Our places and their descriptions are in `Resources/CatalogPlaces.json`.
- When the app opens, a short intro of about five seconds builds the app icon: a Greek temple column rises from its rubble, a plane flies around it and stops, then the view zooms into the column and the app appears. It uses the colors of the chosen theme. A tap skips it, and with Reduce Motion it only fades out. Its code and the drawing of the app icon are in `Views/Intro/`.
- The team rules (branches, commits, reviews, translations) are in [CLAUDE.md](CLAUDE.md).
