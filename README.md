# AEVORA

AEVORA is an iPhone app for tourists in Las Palmas de Gran Canaria. It is a university project by Francesco and Marko, written in Swift and SwiftUI with no third-party packages.

| Tab | What it does |
|---|---|
| Map | Apple Maps view that opens on Plaza de España, with a few places picked by us. The search bar looks for places in the part of the map you are looking at. Tapping a place opens a card with its category, its address and, for our places, a short description. |
| Collection | Your own lists of places, each with a name, an icon and an optional cover photo, saved on the device. |
| Assistant | Chat with an AI assistant for tourists, with ready-made questions and a history of conversations. |
| Profile | App language, appearance (light or dark mode and three color themes), About and the privacy policy. |

The app is in English and can be switched in Profile to Italian, French, Croatian, German or Spanish.

## Build and run

Requires Xcode 27 and iOS 17 or newer. Open `AEVORA.xcodeproj`, choose an iPhone simulator and press Run, or:

```bash
xcodebuild -project AEVORA.xcodeproj -scheme AEVORA -destination 'generic/platform=iOS Simulator' build
```

No setup or keys are needed.

## Notes

- The code follows MVVM: views in `Views/`, one view model per screen in `ViewModels/`, and services behind protocols in `Services/`.
- The real assistant will run on Francesco's own PC. Until it is connected, the app answers with a fixed sample reply.
- Our places and their descriptions are in `Resources/CatalogPlaces.json`.
- The team rules (branches, commits, reviews, translations) are in [CLAUDE.md](CLAUDE.md).
