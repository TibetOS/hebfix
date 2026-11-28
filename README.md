# HebFix

A free, open-source macOS menu-bar app that fixes text typed in the wrong keyboard layout
(US/ABC English ↔ Hebrew) **without switching your input language**.

Typed `akuo` when you meant `שלום`? **Double-tap Shift** to fix the last word in place.
Select text and press **⌃⌥H** (or **Convert Selection** in the menu) to convert a selection.

## What it does

- **Double-tap Shift** — converts the last typed word in place (backspace + Unicode retype).
  If the current word is non-empty, that word is used; otherwise the previous word.
  Double-tap Shift again immediately to undo.
- **Convert Selection** — global shortcut (default <kbd>⌃⌥H</kbd>, changeable in Settings) or
  the menu item. Reads/writes selected text via Accessibility when possible; falls back carefully
  through the front app’s Edit → Copy/Paste menu items (avoids synthetic ⌘C, which some terminals
  type as a stray “c”).
- **Services bonus** — right-click → **Convert Keyboard Layout** still works without the global
  tap (macOS Services). Assign a Services shortcut in System Settings if you like.
- **Mixed text** — majority-script direction detection (existing HebFixCore behavior).
- Does **not** change the active keyboard input source before or after conversion.
- Menu bar only (no Dock icon): Convert Selection, Enable/Pause, Settings…, Launch at Login, Quit.

## Privacy (honest)

HebFix needs **Accessibility** (and possibly **Input Monitoring**) because it:

1. Listens to key-up/down to remember the **physical keys** of the current word, and
2. Uses Accessibility to replace **selected text** in place.

The keystroke buffer lives **in RAM only**. It is cleared on mouse click, app switch, Enter, and
Escape. Nothing is written to disk. There is **no network**, **no telemetry**, and **no logging of
typed text**. Secure text fields (`AXSecureTextField` / Secure Event Input) and apps on the
exclusion list (Terminal, iTerm2, Ghostty, 1Password, Keychain Access, Bitwarden by default) are
skipped.

## Setup

1. Build and open `HebFix.app` (see below).
2. On first launch, HebFix shows an onboarding window. Click **Open Accessibility Settings** and
   enable HebFix under **System Settings → Privacy & Security → Accessibility**.
3. On macOS 27 (and similar builds), adding a non-designated app may present
   **System & App Protection Override**. You chose this architecture; grant it yourself if you want
   the in-place features. HebFix will not approve any prompt for you.
4. If the listen-only event tap cannot start, also enable HebFix under
   **Privacy & Security → Input Monitoring** (onboarding links there when needed).
5. Optional: **Launch at Login** from the menu.

### Signing and TCC

`scripts/make-app.sh` signs with your Apple Development identity (resolved by certificate hash when
the name is ambiguous in Keychain — `galtibet@gmail.com (NXVYDJC69A)`) so Accessibility/Input
Monitoring can bind to the certificate across rebuilds. Override with `CODESIGN_IDENTITY=…` if
needed. If signing fails (keychain prompt, missing identity), the script falls back to **ad-hoc**
signing.

After an ad-hoc rebuild, macOS may forget the grant. Reset and re-add:

```sh
tccutil reset Accessibility com.tibetos.hebfix
# then open System Settings → Privacy & Security → Accessibility and enable HebFix again
```

To keep a stable identity later, use a persistent Apple Development (or Developer ID) certificate
in Keychain and set `CODESIGN_IDENTITY` when running `make-app.sh`.

## Build and install

Requires macOS 13+ and Xcode / Swift 5.9+.

```sh
swift test                 # pure logic tests (no GUI / no event posting)
scripts/make-app.sh        # release build → ./HebFix.app
cp -R HebFix.app /Applications/
open /Applications/HebFix.app
```

Bundle id: `com.tibetos.hebfix`. `LSUIElement` is true (menu bar only).

## Settings

- **Convert Selection shortcut** — recorder for the global hotkey (default ⌃⌥H).
- **Excluded apps** — editable list of bundle IDs (defaults cover common terminals and password managers).
- Short privacy explanation and Services reminder.

## Credits

Architecture inspired by these MIT-licensed open-source macOS layout fixers (no source copied):

- [Perekluk](https://github.com/abaskalov/perekluk) (MIT, © 2025 abaskalov)
- [RuSwitcher](https://github.com/Rashns/RuSwitcher) (MIT, © 2025 Rashns)
- [lang-switcher](https://github.com/romansokolov/lang-switcher) (MIT, © 2026 Roman Sokolov)

## License

[MIT](LICENSE) © 2026 TibetOS

<div dir="rtl">

## בעברית

כתבתם `akuo` במקום "שלום"? לוחצים **Shift פעמיים** — HebFix מתקן את המילה האחרונה במקום.
מסמנים טקסט ולוחצים **⌃⌥H** (או **Convert Selection** בתפריט) כדי להמיר בחירה.

- **לא מחליפים** את שפת המקלדת — רק את הטקסט.
- נדרשת הרשאת **נגישות** (ולפעמים **Input Monitoring**): האפליקציה זוכרת במחשבה (ב־RAM בלבד)
  את המקשים הפיזיים של המילה הנוכחית, ומשתמשת ב־Accessibility כדי להחליף טקסט מסומן.
  הבאפר נמחק בלחיצת עכבר / החלפת אפליקציה / Enter / Escape. אין כתיבה לדיסק, אין רשת,
  אין טלמטריה, ואין לוג של מה שהקלדתם. שדות סיסמה ואפליקציות ברשימת החריגות (טרמינל,
  מנהלי סיסמאות וכו') לא מטופלים.
- ב־macOS 27 הוספת אפליקציה לא־מיועדת עלולה להציג **System & App Protection Override** —
  זו בחירת הארכיטקטורה שלכם; מאשרים לבד אם רוצים את הפיצ'רים האלה.
- **Services:** עדיין אפשר קליק ימין → **Convert Keyboard Layout** בלי ה־tap הגלובלי.

**התקנה:** `scripts/make-app.sh` ואז להעתיק את `HebFix.app` ל־Applications. אחרי פתיחה —
להפעיל ב־הגדרות המערכת ← פרטיות ואבטחה ← נגישות.

</div>
