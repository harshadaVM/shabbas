# Shabbas (शाब्बास) brand kit

Tagline: **जमतंय जमतंय!**
Women's health and diet tracker. The brand is confident, sassy and disciplined, with a warm heart.

Every file in this kit was built from vector masters. The Marathi lettering has been converted to outlines, so the SVGs render correctly without the fonts installed.

---

## Folder map

| Folder | What's inside | Use it for |
|---|---|---|
| `01-logo/` | Emblem (with and without tagline), wordmark (navy on light, cream on navy), tagline pill. SVG + PNG | Marketing, onboarding, social, documents |
| `02-app-icon/` | 1024 master, iOS `AppIcon.appiconset`, iOS legacy sizes, Android mipmaps (legacy, round, adaptive layers, monochrome), Play Store 512 | Store listing and home-screen icon |
| `03-launch-screen/` | iOS launch icon @1x/2x/3x, Android 12+ splash icon per density, `splash_theme.xml`, full-screen previews | OS launch screen shown while the app process starts |
| `04-splash-screen/` | Final-frame images (iPhone and Android), animation layers (SVG), `splash-animation-preview.html` | In-app animated splash |
| `05-app-bar/` | App bar wordmark (light and dark bars) @1x/2x/3x, square app bar mark, Android notification icon | Top app bar / navigation bar, status-bar notifications |
| `06-feature-icons/` | Cycle, water, steps, medicine, checklist, diet. SVG + PNG 48/96/192 | Home tiles, tab bar, feature headers |
| `07-colors/` | `shabbas-colors.json`, CSS variables, Android `colors.xml`, Compose `ShabbasColors.kt`, SwiftUI `ShabbasColors.swift`, Flutter `shabbas_colors.dart`, iOS `Colors.xcassets`, palette sheet | Theming in code |
| `08-fonts/` | Baloo 2 (ExtraBold + variable), Mukta Bold / ExtraBold, OFL licences | In-app typography |
| `_masters-svg/` | Source SVGs for every export | Re-exporting at new sizes |

---

## Colour palette

| Token | Hex | RGB | Role | Use |
|---|---|---|---|---|
| `navy` | `#293557` | 41, 53, 87 | Primary / ink | Wordmark, text, outlines, primary buttons, dark app bar |
| `amber` | `#DBA323` | 219, 163, 35 | Accent / success | Checkmarks, wins, streaks, progress fills |
| `orange` | `#D68034` | 214, 128, 52 | Secondary | Sparkles, highlights, badges |
| `teal` | `#36545A` | 54, 84, 90 | Tertiary | Inner ring, chips, calm secondary info |
| `butter` | `#F9E4AD` | 249, 228, 173 | Surface variant | Badge fills, cards, selected states |
| `cream` | `#F8F1DE` | 248, 241, 222 | Background | App, launch and splash background |
| `amberLight` | `#F5C04A` | 245, 192, 74 | On-primary accent | Text on navy (tagline pill) |
| `white` | `#FFFFFF` | 255, 255, 255 | Surface | Cards on cream |

Use them in roughly these proportions: cream 50%, navy 18%, butter 13%, amber 11%, orange 5%, teal 3%.

### Text contrast (WCAG 2.1)

| Text on background | Ratio | Pass |
|---|---|---|
| Navy on cream | 10.7:1 | AA (all text) |
| Navy on butter | 9.6:1 | AA (all text) |
| Navy on white | 12.1:1 | AA (all text) |
| Amber light on navy | 7.2:1 | AA (all text) |
| Cream on navy | 10.7:1 | AA (all text) |
| White on teal | 8.2:1 | AA (all text) |
| Navy on amber | 5.3:1 | AA (all text) |
| Teal on cream | 7.2:1 | AA (all text) |
| Navy on orange | 4.0:1 | Large text only (18pt+ or 14pt bold) |
| White on orange | 3.0:1 | Large text only. Use orange for shapes, not small text |

---

## Typography

| Use | Font | Weight | Notes |
|---|---|---|---|
| Logo, screen titles, big numbers | Baloo 2 | ExtraBold (800) | Rounded, bold Devanagari + Latin |
| Tagline, buttons, body, labels | Mukta | Bold (700) / ExtraBold (800) for emphasis | Clean Devanagari + Latin, very legible small |

Both fonts are under the SIL Open Font License (free for apps, including commercial use). The licence files are in `08-fonts/`.

---

## App icon

- **Master:** `02-app-icon/app-icon-1024.png` (1024×1024, sRGB, no transparency, square corners). iOS and Android round the corners themselves, so don't round the master.
- **iOS:** drop `ios/AppIcon.appiconset` into `Assets.xcassets` (Xcode 14+ single-size). Older projects can use `ios/legacy-sizes/`.
- **Android:**
  - Copy everything under `android/res/` into `app/src/main/res/`.
  - Adaptive icon: background is `@color/shabbas_cream` (from `07-colors/android-colors.xml`). Foreground keeps the artwork inside the 66 dp safe zone of the 108 dp canvas.
  - `ic_launcher_monochrome` is the Android 13+ themed-icon layer: the check and sparkle only.
- **Play Store:** `android/play-store-icon-512.png`.
- **Size note:** the emblem has fine detail. Under about 48 px the badges become small dots, and the check and शाब्बास carry the icon.

---

## Launch screen (OS-level, static)

Shown by the operating system while the app starts. It should look like the first frame of the splash, so the switch is seamless.

**iOS (LaunchScreen.storyboard or Info.plist `UILaunchScreen`):**
- **Background colour:** cream `#F8F1DE`.
- **Image:** `03-launch-screen/ios/launch-icon.png` (+ @2x, @3x), centred, at 128×128 pt.

**Android 12+ (SplashScreen API):**
- Copy `03-launch-screen/android/res/` into `app/src/main/res/`.
- Set your launcher activity theme to `Theme.Shabbas.Starting` (in `values/splash_theme.xml`). Call `installSplashScreen()` before `setContentView`.
- The icon is a 288 dp canvas with the artwork inside the 192 dp circle Android masks to.
- For older Android, use the same background colour plus `splash_icon` centred in a `windowBackground` layer-list.

Previews: `03-launch-screen/preview/`.

---

## Splash screen (in-app, animated)

**Static fallback / final frame:** `04-splash-screen/splash-final-frame-*.png`.

**Animation:** open `splash-animation-preview.html` in a browser to watch it, and use Replay to run it again. The layers in `animation-layers/` all share one 1000×1000 coordinate box, so stacking them in number order rebuilds the emblem exactly.

### Animation timeline (about 4 s total)

| Time | Element | Motion |
|---|---|---|
| 0.0–0.25 s | 6 feature badges | Pop in (scale 0 → 0.9) at scattered spots across the screen |
| 0.25–0.65 s | Badges | One hop up (−40 units) and down, all together |
| 0.65–2.2 s | Badges | Each loops in a circle (radius 48) around its spot twice while spinning 720°. Badges 1, 3, 5 go clockwise; 2, 4, 6 go anticlockwise, all on the same beat |
| 2.35–2.9 s | Badges | Fly to their ring positions, overshoot to scale 1.12, settle to 1.0 |
| 2.8–3.7 s | Rings (4) | Stroke draws on (dash offset 100 → 0) |
| 2.7–3.3 s | शाब्बास | Fade in and rise 16 units |
| 3.2–3.65 s | Gold check | Stroke draws on |
| 3.6 s → loop | Sparkles | Twinkle (scale 0 → 1.25 → 1), 1.6 s loop |
| 3.7–4.3 s | Tagline pill | Fade in and rise |
| 4.0 s → loop | Loading dots | Navy, amber, orange bounce in sequence (1.2 s loop) |

- **Easing:** badges use `cubic-bezier(.45,0,.35,1)`; draws and fades use ease-out.
- **Reduced motion:** when the OS "reduce motion" setting is on, skip the animation and show the final frame.
- **Lottie:** to make a Lottie file, import the layer SVGs into After Effects (or LottieFiles' SVG-to-Lottie tool) and key the timeline above.

Badge start offsets on a 390×844 pt screen, with the emblem centre at (195, 325):
cycle (90, 120), water (318, 205), steps (312, 640), medicine (200, 745), checklist (70, 560), diet (78, 380).

---

## App bar

| File | Use |
|---|---|
| `05-app-bar/appbar-logo-light.svg` / `png/appbar-logo-light@*.png` | Navy wordmark for cream/white app bars. 32 dp/pt tall in a 56 dp bar |
| `05-app-bar/appbar-logo-dark.svg` / `png/appbar-logo-dark@*.png` | Cream wordmark for a navy app bar |
| `05-app-bar/appbar-mark.svg` / `png/appbar-mark@*.png` | Square emblem, 32 dp, for compact bars or the avatar slot |
| `05-app-bar/android/res/drawable-*/ic_stat_shabbas.png` | Android status-bar notification icon (white on transparent, 24 dp). Tint with navy via `setColor()` |

- **Recommended app bar:** cream `#F8F1DE` background, the navy wordmark on the left, and navy icons at 24 dp.
- **Dark variant:** navy background with the cream wordmark and amber-light accents.

---

## Feature icons

`06-feature-icons/`: cycle (मासिक पाळी), water (पाणी), steps (पावले), medicine (औषध), checklist (रोजचं काम / habits), diet (आहार).
Each is a butter circle with a cream ring. Keep a minimum size of 40 dp.

---

## Logo usage rules

- **Clear space:** leave space on every side equal to the height of one badge.
- **Minimum size:** emblem at 96 px / 48 dp; wordmark at 24 dp tall.
- **Background:** place the logo on cream, white or butter. On navy, use the cream wordmark.
- **Don't:** recolour the badges, stretch the emblem, add gradients or shadows, or retype शाब्बास in another font.
