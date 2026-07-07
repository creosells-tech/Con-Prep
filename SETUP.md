# Con Prep — macOS / Xcode Setup

This project is developed on a Windows PC and built/tested on a separate
macOS VM. This file covers the macOS side of that workflow.

## Prerequisites

- macOS with Xcode 15 or later installed (App Store or developer.apple.com)
- Git (bundled with Xcode Command Line Tools — `xcode-select --install`)

## 1. Clone the repo

```bash
git clone <YOUR_GITHUB_REPO_URL> ConPrep
cd ConPrep
```

## 2. Open in Xcode

```bash
open ConPrep.xcodeproj
```

Xcode will index the project. No package resolution step is needed — this
project has zero third-party dependencies.

## 3. Select a simulator

In the scheme toolbar at the top of the Xcode window, click the device
selector (next to the "ConPrep" scheme) and choose any iPhone simulator
running iOS 17 or later (e.g. "iPhone 15").

## 4. Build and run

Press **⌘R**, or click the ▶ Run button.

The app should build and launch in the simulator showing the **My
Conventions** empty state. All data is stored locally on-device (JSON files
in the app's Documents directory) — there's no backend or network
configuration required.

## Pulling future changes

After the Windows side pushes new commits:

```bash
git pull
```

Then re-open/re-build in Xcode. If you added new files on the Windows side
by hand (outside Xcode), you'll need to add them to the Xcode project via
**File > Add Files to "ConPrep"...** on the Mac, since file references live
inside `project.pbxproj`. Files added *from Xcode itself* on the Mac already
handle this automatically.

## Troubleshooting

- **"No such module" errors**: Clean the build folder with **⇧⌘K**, then
  rebuild.
- **Signing errors when running on a physical device**: Select the
  `ConPrep` target > **Signing & Capabilities** and choose your own Apple
  ID / Team. The simulator does not require signing.
- **Simulator not listed**: Open **Xcode > Settings > Platforms** and
  install an iOS simulator runtime.
