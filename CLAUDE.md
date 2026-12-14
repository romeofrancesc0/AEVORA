# AEVORA

AEVORA is a tourist app for iOS, built as a university project (graded at the exam, including the commit history).
The team is **Francesco** and **Marko**. This file is the single source of project rules for both of them and for any AI coding agent working in this repository.

> Personal preferences (tone, language of explanations, etc.) do **not** belong here. Keep them in `CLAUDE.local.md`, which is ignored by git.

## 1. What the app is

A tourist app with a bottom tab bar. Each tab has one specific function:

| Tab | Purpose | Owner |
|---|---|---|
| **Map** | Map of the city, starts on Plaza de España, Las Palmas de Gran Canaria. Has a **search bar at the top** to search for places | Marko |
| **Collection** | The user's collections (function still to be defined) | Francesco |
| **Assistant** | AI assistant for tourists | Francesco |
| **Profile** | User profile and app settings (including language) | Marko |

Tab order in the bar: Map, Collection, Assistant, Profile. There is no separate Search tab: searching happens through the search bar on the Map tab.

Current state: all four tabs work. Map opens on the user's position (Plaza de España if the position is not available), searches places with Apple Maps, shows the featured places of our own catalog (`Resources/CatalogPlaces.json`) and opens a card with the category and the address. For catalog places the card has a short description and can be pulled up for a longer one, both in the app language. From the card a place can be saved to a collection. Collection saves the user's lists of places and cover photos on the device and shows the same descriptions on the place page. Assistant answers with a language model served by Ollama on the PC (`OllamaAssistantService`) and shows bold text and bullet lists in the replies. Without the local connection file it answers with a sample reply (`MockAssistantService`). Profile has language, appearance (mode and theme), About and the privacy policy. New users get the Volcano theme, with the mode following the system. At launch a short intro (`Views/Intro`) builds the app icon, a temple column with a plane flying around it, in the colors of the chosen theme, then reveals the app. The shared design system is in `AEVORA/Theme`. Automatic tests (Swift Testing) are in `AEVORATests`.

## 2. Technology

- **Swift and SwiftUI only.** No other languages or stacks inside the app.
- Minimum iOS 17.0, iPhone only.
- Xcode 27 or newer.
- **No third-party packages** (no Swift Package dependencies) unless Francesco and Marko both agree first.
- Apple frameworks (MapKit, CoreLocation, ...) are fine.

### The one exception: the AI assistant backend

The assistant runs **locally on Francesco's desktop PC in Palermo (Italy)**: an NVIDIA RTX 5070 with 12 GB of VRAM. This avoids paying for a server. The model must be fast and good at online search. It runs in **Ollama**; the current model is `qwen3.5:9b`, which has no online search yet. The iOS app talks to that PC over the network.

Rules for this exception:
- The **app side stays 100% Swift**. Only the model runtime on the PC may use other tools.
- Everything that talks to the PC lives in **one place** in the app (`Services/Assistant`). The rest of the app must not know where or how the assistant runs.
- The PC-side code is **not part of the app target** and is not added to this repository without a decision from both of us.
- **No addresses, tokens, keys or passwords in the repository.** Connection settings live in a local file that git ignores (`AEVORA/Resources/SecretsAssistant.json`), plus an example file without real values (`AEVORA/Services/Assistant/AssistantConnection.example.json`).
- The PC is **not exposed to the internet**. It is reached only through our Tailscale network, over HTTPS (`tailscale serve`, tailnet only), and Tailscale authenticates every device. The PC firewall blocks direct access to Ollama. Never rely on the address being secret, and never open it to the internet (for example with Tailscale Funnel) without adding authentication to every request.
- The PC can be off or unreachable. The app must handle this with a clear message and must never freeze or crash.

## 3. Architecture: MVVM

- **View**: SwiftUI only. No business logic, no networking.
- **ViewModel**: `@MainActor @Observable final class`, one per screen or tab. Holds state and logic.
- **Model**: plain `struct`s.
- **Service**: networking, location, search, assistant client. Injected into ViewModels through a protocol so it can be replaced in tests and previews.
- A View never calls a Service directly.

Folder layout (the repository root is the `AEVORA` folder):

```
AEVORA/                     <- repository root
├── CLAUDE.md
├── .gitignore
├── AEVORA.xcodeproj
└── AEVORA/                 <- source code
    ├── AEVORAApp.swift
    ├── Views/              <- one folder per tab: Map, Collection, Assistant, Profile
    ├── ViewModels/
    ├── Models/             <- created when first needed
    └── Services/           <- created when first needed
```

Do not create folders or layers ahead of need.

## 4. Languages (localization)

- The app is **in English** by default.
- The user can change the language **in the app settings** (inside the Profile tab) to: **Italian, French, Croatian, German, Spanish**.
- Supported language codes: `en` (base), `it`, `fr`, `hr`, `de`, `es`.
- Never hardcode user-visible text. Use a **String Catalog** (`Localizable.xcstrings`) and SwiftUI localized strings.
- A feature is not finished until **every new string is translated into all five languages**.
- Code, identifiers, comments and commit messages are in English.

## 5. Git workflow

### Branches

- `main` always builds and runs. **Nobody commits directly to `main`.**
- One branch per piece of work, short-lived. Names are lowercase with hyphens:
  - `section/<name>` for work on a section: `section/map`, `section/collection`, `section/assistant`, `section/profile`
  - `section/<name>-<topic>` for a smaller, separate piece of work inside a section, for example `section/profile-language-settings`
  - `shared/<topic>` for files that belong to both of us (tab bar, app entry point, project settings, shared models), for example `shared/localization-setup`
  - `fix/<section>-<topic>` for bug fixes, for example `fix/map-search-empty-results`
- Ownership: Francesco works on **Collection** and **Assistant**, Marko works on **Map** (including its search bar) and **Profile**. Each can have several branches at once.
- Changes to shared files (`RootTabView.swift`, `AEVORAApp.swift`, the Xcode project, the String Catalog structure) go in their own small `shared/...` branch and are announced to the other person.
- Do not change the other person's area without asking.
- Merge into `main` through a **pull request reviewed by the other person**. Update your branch from `main` before opening it.

### Commit messages

Every commit message is in **English** and follows this structure:

```
<type>(<scope>): <summary>

<body: optional, explains what and why>
```

- **type**: `feat`, `fix`, `refactor`, `style`, `docs`, `test`, `build`, `chore`
- **scope**: `map`, `collection`, `assistant`, `profile`, `app`, `i18n`, `project`
- **summary**: imperative mood, lowercase, no final period, **72 characters or fewer** (`add`, not `added`)
- **body**: optional, separated by a blank line, wrapped at about 72 characters
- One commit = one logical change. The history is graded, so keep commits small and readable.
- **Fixed rule, always: never add `Co-Authored-By` lines, or any other AI attribution, to a commit message.** This applies to everyone, including AI agents, with no exceptions and whatever default a tool may have. A commit carries only the name of the person who made it.

Examples:

```
feat(map): center the camera on Plaza de España
fix(map): show an empty state when a place search has no results
chore(project): add the git ignore file
```

### Approval rule for AI agents (mandatory)

An AI agent **must never commit or push on its own.**

1. Before **every commit**, show the full proposed commit message and the list of files, then **wait for an explicit yes**.
2. Before **every push**, ask again and **wait for an explicit yes**. A yes to the commit is not a yes to the push.
3. Never run `git init`, `push --force`, `reset --hard`, or delete a branch without being explicitly asked.
4. Never commit secrets, build output or files ignored by `.gitignore`.
5. Never add `Co-Authored-By` lines or any other AI attribution to a commit message (fixed rule, see "Commit messages").

## 6. Working style (for humans and AI agents)

- Work in **small steps**, one logical change at a time. Do not build features ahead of what was asked.
- Prefer the simplest thing that works. No abstractions "for later".
- Before adding a dependency, a new folder structure or a new tool, **ask**.
- Follow the existing code style. Keep Views small. Add a `#Preview` for every View.
- `AEVORA.xcodeproj` uses a synchronized folder: new files placed in `AEVORA/` are picked up automatically. **Do not edit `project.pbxproj` by hand**; change project settings in Xcode.

## 7. Build, run, and "done"

Build from the command line:

```bash
xcodebuild -project AEVORA.xcodeproj -scheme AEVORA -destination 'generic/platform=iOS Simulator' build
```

Or press Run in Xcode on any iPhone simulator.

Run the automatic tests from Xcode (Product > Test) or from the command line:

```bash
xcodebuild -project AEVORA.xcodeproj -scheme AEVORA -destination 'platform=iOS Simulator,name=iPhone 17' test
```

A change is **done** only when:
- it builds with no new warnings,
- the automatic tests pass, and new logic in a ViewModel or Model comes with a test,
- it has been run in the simulator and checked by eye,
- all new user-visible strings are localized in the five languages,
- it contains no secrets and no unrelated changes.

## 8. Privacy and security

- Location is requested only **when the app is in use**, with a clear explanation text. Ask for the permission only when a feature needs it.
- Never log personal data or location.
- Secrets never go in the repository (see the assistant section).

## 9. Do not

- Add other languages, frameworks or stacks to the app.
- Change the architecture or rename the four tabs without both of us agreeing.
- Rewrite or reformat the other person's files.
- Commit generated files (`DerivedData`, `xcuserdata`, `.DS_Store`).
