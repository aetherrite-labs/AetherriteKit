# AetherriteKit

Aetherrite Labs' internal Swift package of shared components for use across app
projects. Each shared module ships as its own library product, so an app depends
only on what it needs.

## Products

| Product      | What it provides                                              |
| ------------ | ------------------------------------------------------------ |
| `BrandLogos` | AI provider logos (Claude, OpenAI, Gemini) for SwiftUI/UIKit/AppKit |

## Installation

Add the package in Xcode (**File ▸ Add Package Dependencies…**) using the repo
URL, or in another package's `Package.swift`:

```swift
.package(url: "https://github.com/aetherrite-labs/AetherriteKit.git", from: "0.1.0"),
```

Then add the product to a target:

```swift
.target(name: "YourApp", dependencies: [
    .product(name: "BrandLogos", package: "AetherriteKit"),
]),
```

For local iteration, drag the `AetherriteKit` folder into your Xcode project as a
local package.

## BrandLogos

```swift
import BrandLogos

BrandLogo.claude.image()            // configured default style
    .resizable()
    .scaledToFit()
    .frame(width: 24, height: 24)

BrandLogo.openai.image(.official)   // explicit per-call override
BrandLogo.claude.displayName        // "Claude"
BrandLogo.allCases                  // [.claude, .openai, .gemini]
```

### Neutral vs. official artwork

Every provider ships in two styles, selected by `LogoStyle`:

- **`.neutral`** (default) — generic, non-trademarked glyphs bundled with the
  package. Safe for App Review and any context where you don't want trademark
  exposure.
- **`.official`** — each provider's real brand mark. These ship as authentic
  single-path glyphs from [Simple Icons](https://simpleicons.org) (`claude`,
  `googlegemini`, and `openai`), colored in each brand's hex (OpenAI in black).
  The SVG files are CC0, but **the marks remain each owner's trademark** —
  using them is your responsibility: follow their brand guidelines and don't
  imply affiliation or endorsement. To use full-color press-kit artwork instead,
  drop it into the imagesets under
  `Sources/BrandLogos/Resources/Logos.xcassets/Official/`.

Set the app-wide default once at launch — for example, gate official assets
behind a build flag so App Store builds stay neutral:

```swift
#if OFFICIAL_BRAND_ASSETS
BrandLogos.defaultStyle = .official
#endif
```

> Note: with this runtime switch, both asset sets are compiled into the binary.
> If you ever need the trademarked artwork *physically absent* from a build, the
> public API is designed so it can be split into a separate `BrandLogosOfficial`
> product later without source changes for callers.

### Replacing a placeholder logo

1. Drop the official `.svg` (or PDF) into the matching `*.imageset` folder under
   `…/Official/`, keeping the filename (e.g. `claude-official.svg`).
2. Update that imageset's `Contents.json` `filename` if the extension changed.
3. Keep **Preserve Vector Data** on so it scales crisply.

## Adding a new provider

1. Add a case to `BrandLogo` and a `displayName` entry.
2. Add `<case>-neutral.imageset` and `<case>-official.imageset` under the
   `Neutral/` and `Official/` folders.

## Development

```sh
swift build
swift test
```
