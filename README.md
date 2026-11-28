# HebFix

A free, open-source macOS menu-bar app that fixes text typed in the wrong keyboard layout.
Typed `akuo` when you meant `שלום`, or `יקךךם` when you meant `hello`? Select it, press
your Services shortcut (e.g. <kbd>⌃⌥H</kbd>), and HebFix converts it in place.

## What it does

- Converts the selected text in any app **by physical key position** between US QWERTY and the
  Israeli standard Hebrew layout (SI-1452), including punctuation and final letters (ך ם ן ף ץ).
- Picks the direction automatically: mostly Latin letters → Hebrew, mostly Hebrew letters → English.
  On a tie, the last letter decides. Text without letters is left alone.
- Keeps digits, spaces, newlines and any other unmapped characters as they are.
- Switches the keyboard input source to the target language (ABC/U.S. or Hebrew).
- Lives in the menu bar only, with no Dock icon: Convert Clipboard, Settings…, Launch at Login, Quit.
- Uses macOS **Services** for in-place conversion — no Accessibility permission, and never approve
  **System & App Protection Override** (it is not required and must not be used).

## Build and install

Requires macOS 13+ and Xcode or the Swift 5.9+ toolchain.

```sh
swift build                      # debug build
swift test                       # conversion and detection tests
scripts/make-app.sh              # release build wrapped as ./HebFix.app
cp -R HebFix.app /Applications/
open /Applications/HebFix.app
```

`swift run HebFix` works for development too. Launch at Login and Services registration need the `.app`.

## One-time Services setup

1. Launch **HebFix.app** at least once so macOS registers the service.
2. Open **System Settings → Keyboard → Keyboard Shortcuts → Services**.
3. Under **Text**, enable **Convert Keyboard Layout**.
4. Assign a shortcut such as <kbd>⌃⌥H</kbd> (Control-Option-H), or another combination you prefer.

After that, select text in any app and press the shortcut to convert it in place. **Launch at Login**
(in the HebFix menu) keeps the app running so the service stays available after restart.

The app is not notarized (the build script signs it ad hoc). If macOS blocks it on first launch,
**right-click HebFix.app → Open** and confirm. On macOS 15 and later, use
**System Settings → Privacy & Security → Open Anyway** instead.

## Menu bar

- **Convert Clipboard** — converts the current clipboard string in place (no selection needed).
- **Settings…** — short reminder of the Services shortcut setup above.
- **Launch at Login** — registers or unregisters via `SMAppService` (requires the `.app` bundle).

## Layout notes

- The mapping follows SI-1452 (macOS "Hebrew – PC"): `q→/`, `w→'`, `` `→; ``, `'→,`, `,→ת`,
  `.→ץ`, `/→.`, `;→ף`. The bracket pairs `[] () {} <>` are mirrored, as on the real layout.
- Apple's default "Hebrew" layout differs on three keys (`׳` on W, `״` on Shift-', `₪` on Shift-7).
  HebFix understands those too when converting to English.
- Uppercase Latin letters (Caps Lock) map to the same Hebrew letters. Hebrew has no case, so a round
  trip comes back lowercase.

## License

[MIT](LICENSE) © 2026 TibetOS

<div dir="rtl">

## בעברית

כתבתם `akuo` במקום "שלום", או `יקךךם` במקום "hello"? מסמנים את הטקסט, לוחצים את קיצור ה־Services
(למשל <kbd>⌃⌥H</kbd>), ו-HebFix מתקן אותו במקום.

- HebFix ממיר לפי המיקום הפיזי של המקשים, בין QWERTY אמריקאי לפריסה העברית התקנית (ת״י 1452),
  כולל סימני פיסוק ואותיות סופיות.
- הכיוון נקבע אוטומטית: טקסט שרובו באותיות לטיניות הופך לעברית, וטקסט שרובו בעברית הופך לאנגלית.
  אחרי ההמרה שפת המקלדת מתחלפת לבד.
- ההמרה במקום עוברת דרך **Services** של macOS — בלי הרשאת נגישות, ובלי לאשר
  **System & App Protection Override** (לא נדרש ואסור להשתמש בו).

**התקנה:** מריצים `scripts/make-app.sh` ומעתיקים את `HebFix.app` לתיקיית Applications. האפליקציה
לא עברה נוטריזציה, אז אם macOS חוסם אותה בפתיחה הראשונה: קליק ימני עליה ← Open. ב-macOS 15 ומעלה:
הגדרות המערכת ← פרטיות ואבטחה ← Open Anyway.

**הפעלה חד־פעמית של ה־Service:** מריצים את HebFix לפחות פעם אחת, ואז:
הגדרות המערכת ← מקלדת ← Keyboard Shortcuts ← Services ← Text ← מפעילים
**Convert Keyboard Layout** ומקצים קיצור (למשל <kbd>⌃⌥H</kbd>).
**Launch at Login** בתפריט HebFix משאיר את האפליקציה זמינה אחרי הפעלה מחדש.

</div>
