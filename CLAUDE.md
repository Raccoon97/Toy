# CLAUDE.md

This file provides guidance for AI assistants working with this repository.

## Repository Overview

A personal iOS learning repository ("Toy Project") containing small practice apps built with Swift and UIKit. Documentation is written in Korean.

## Repository Structure

```
Toy/
├── README.md          # Root index (Korean) linking to sub-projects
├── CLAUDE.md          # This file
├── RichMan/           # iOS app: static gem image display
│   ├── README.md
│   ├── RichMan/       # Swift source files
│   │   ├── AppDelegate.swift
│   │   ├── SceneDelegate.swift
│   │   ├── ViewController.swift
│   │   ├── Assets.xcassets/
│   │   └── Base.lproj/  (Main.storyboard, LaunchScreen.storyboard)
│   └── RichMan.xcodeproj/
└── DiceRoll/          # iOS app: two-dice roller
    ├── README.md
    ├── DiceRoll/      # Swift source files
    │   ├── AppDelegate.swift
    │   ├── SceneDelegate.swift
    │   ├── ViewController.swift
    │   ├── Dice.swift    # Core game logic
    │   ├── Assets.xcassets/
    │   └── Base.lproj/   (Main.storyboard, LaunchScreen.storyboard)
    └── DiceRoll.xcodeproj/
```

## Technology Stack

- **Language:** Swift
- **UI Framework:** UIKit (storyboard-based)
- **Architecture:** MVC (Model-View-Controller)
- **App Lifecycle:** AppDelegate + SceneDelegate (iOS 13+)
- **Build System:** Xcode
- **External Dependencies:** None (pure native iOS)

## Building and Running

There are no scripts or Makefiles. All builds are performed through Xcode:

```bash
# Build from command line (requires Xcode installed)
xcodebuild -project RichMan/RichMan.xcodeproj -scheme RichMan build
xcodebuild -project DiceRoll/DiceRoll.xcodeproj -scheme DiceRoll build
```

Normally, open the `.xcodeproj` file in Xcode and run on a simulator or device.

## Project Summaries

### RichMan
A minimal single-scene app that displays a gem image using `UIImageView` and `UILabel` with AutoLayout. No interactive logic — purely a layout/display exercise.

### DiceRoll
A single-scene app with two dice. Tapping the roll button randomizes both dice images and updates result labels.

- **`Dice.swift`** — Contains the `Dice` class with:
  - `diceArray: [UIImage]` — array of dice face images loaded via image literals
  - `rollDice(_ result: UILabel, _ dice: UIImageView)` — picks a random index and updates both the label and image view
- **`ViewController.swift`** — Holds two `Dice` instances and two sets of `@IBOutlet` connections; `@IBAction rollBtnPressed` calls `rollDice` on both

## Code Conventions

- **Naming:** PascalCase for types, camelCase for properties and methods (standard Swift)
- **UI wiring:** `@IBOutlet` for views, `@IBAction` for button callbacks — connected via storyboard
- **Comments:** Written in Korean
- **No linting tools** or SwiftLint configuration present

## Testing

No test targets or test files exist. Testing is done manually in the Xcode simulator.

## Git Workflow

- Main branch: `main` (remote `origin/main`)
- Development branches follow the pattern: `claude/<description>-<id>`
- Commits use short descriptive messages in English or Korean

## Adding New Projects

Follow the existing pattern:
1. Create a new folder at the repo root named after the project
2. Create the Xcode project inside that folder (`ProjectName/ProjectName.xcodeproj`)
3. Add a `README.md` inside the project folder describing what it does
4. Add a link to the new project in the root `README.md`
