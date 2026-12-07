# Rive Splash Screen for Flutter

A **Rive splash screen for Flutter** that waits for your app instead of a hard-coded timer. The animation plays an intro, loops for as long as your real startup work takes, and plays its outro only when the app says "ready". It's all driven by **Rive Data Binding** (View Models), not the deprecated state machine inputs.

This repo goes with my article **[Rive Splash Screen in Flutter: An Animated Launch That Waits for Your App](https://dev.to/hireriveanimator/rive-splash-screen-in-flutter-an-animated-launch-that-waits-for-your-app-data-binding-46ee)**, which explains every step.

- Targets the stable Rive Flutter runtime, `rive: ^0.14.11`
- On a fast device the user still sees the full intro and outro. On a slow one the loop just keeps playing.
- If the `.riv` fails to load, the app still opens.

## Files

| File | What it does |
|---|---|
| [`lib/rive_splash.dart`](lib/rive_splash.dart) | The `RiveSplash` widget: loads the file, binds the View Model, reports progress, waits for `done` |
| [`lib/main.dart`](lib/main.dart) | `RiveNative.init()` and an example `initApp` with placeholder startup tasks |
| [`assets/`](assets/) | Put your `splash.riv` here |

## How the Rive file is set up

This is the contract between the animator and the developer. If you hire someone to animate your splash, send them this list.

**View Model `Splash`**, assigned to the artboard, with a "Default" instance:

- `progress` (Number, 0 to 100): written by the app. Bind it to a bar's width or a trim path's end.
- `phase` (Enum: `loading`, `ready`, `done`): starts at `loading`. The app sets `ready`; Rive sets `done`.

**State machine:**

1. **Intro** (one-shot): the logo builds in. Its first frame matches the native launch image.
2. **Loop**: a seamless loop. Intro → Loop uses Exit Time 100%, so the intro always finishes.
3. **Outro** (one-shot): Loop → Outro has one condition: `phase` equals `ready`.
4. On the transition out of Outro (Exit Time 100%), a **View Model Change** action sets `phase` to `done`. That's how the animation tells your code it has finished.

## Avoid the flash between native and Flutter

The OS shows the native launch screen before Flutter draws anything, and that screen can't be a Rive animation. To make the handoff invisible, use the **same background color** in three places (the native launch screen, the Flutter widget and the Rive artboard), and make the first frame of the intro look like the native launch image.

## Keep the splash .riv small

- Ship it as an asset, not a URL.
- Compress raster images (WebP) and size them to how they appear on the artboard.
- Subset fonts, or convert the wordmark to shapes.
- Clean up vectors traced from raster or generated with AI.
- End the outro on a still frame so the runtime can rest.

## Using rive 0.15 (dev)?

Data Binding happens when you construct `RiveWidgetController`, and `dataBind()` is removed. Use `_controller!.viewModelInstance` and drop `_vmi?.dispose()`. Everything else stays the same.

## Need a Rive animator?

I'm Maxim, a Rive animator and motion designer with 10+ years of experience and 100+ projects. I make interactive mascots, animated logos and icons, UI animations and **splash screens**, delivered with a clean developer handoff: View Models named and documented, like the contract above.

**See my work and get a quote at [hireriveanimator.com](https://hireriveanimator.com/).**

## License

MIT
