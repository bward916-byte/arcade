# HandDrawnSprites

One Swift package holding the hand-drawn sprites from the native games:
Dustfall III, Dunefall, Quartzsite Winter, Floor Zero, Far Horizon, Broadside (drawn in code),
plus Ashwinter's rendered props and Marble Descent's foliage textures (pictures).

Each code-drawn sprite is drawn by that game's **own renderer**, copied into the package,
so a sprite here looks exactly as it does in the game.

## Use it

Add the package (local path `sprite-library/`) to an Xcode project, then:

```swift
import HandDrawnSprites

let horse = SpriteLibrary.sprite("dustfall-iii/horse-bay-galloping")!
let sheet = horse.sheet()        // every frame side by side (CGImage)
let one   = horse.frame(3)       // a single frame
let tex   = SKTexture(cgImage: one!)
```

`SpriteLibrary.all` lists every sprite; each has `game`, `name`, `group`, `width`/`height` (game points),
`frames`, `fps` and a default `scale`.

## Layout

- `Sources/SpriteCatalog` — the `Sprite` type.
- `Sources/<Game>Art/Vendor` — that game's drawing code, copied by `tools/vendor.py`. Don't edit; re-run the script.
- `Sources/<Game>Art/Sprites.swift` — the list of sprites for that game: what to draw and how it moves.
- `Tests/GalleryTests` — renders every sprite to PNG for the gallery page.
- `tools/gallery.py` + `gallery.html` — builds the gallery page from those PNGs.

## Refresh after a game changes

```
git fetch origin dustfall3-native dunefall-native quartzsite-native floorzero-native farhorizon-native broadside-native ashwinter-native marbledescent-native
python3 sprite-library/tools/vendor.py
```

Pushing to the `sprite-library` branch runs the **Sprite Library** workflow: it builds the package on an
iOS simulator, renders every sprite, and pushes the pictures to the `sprite-library-gallery` branch.
