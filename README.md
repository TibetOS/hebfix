# HebFix

A free, open-source macOS menu-bar app that fixes text typed in the wrong keyboard layout.
Typed `akuo` when you meant `שלום`, or `יקךךם` when you meant `hello`? Select it, press
<kbd>⌃⌥H</kbd>, and HebFix converts it in place.

## What it does

- Converts the selected text in any app **by physical key position** between US QWERTY and the
  Israeli standard Hebrew layout (SI-1452), including punctuation and final letters (ך ם ן ף ץ).
- Picks the direction automatically: mostly Latin letters → Hebrew, mostly Hebrew letters → English.
  On a tie, the last letter decides. Text without letters is left alone.
- Keeps digits, spaces, newlines and any other unmapped characters as they are.
- Switches the keyboard input source to the target language (ABC/U.S. or Hebrew).
- Restores your previous clipboard (every item and type) after pasting.
- Lives in the menu bar only, with no Dock icon: Convert Selection, Settings…, Launch at Login, Quit.

## Build and install

Requires macOS 13+ and Xcode or the Swift 5.9+ toolchain.

```sh
swift build                      # debug build
swift test                       # conversion and detection tests
scripts/make-app.sh              # release build wrapped as ./HebFix.app
cp -R HebFix.app /Applications/
open /Applications/HebFix.app
```

`swift run HebFix` works for development too. Launch at Login needs the `.app`.

## Permissions

The hotkey itself needs no permission. Copying and pasting the selection simulates ⌘C/⌘V, which
requires **Accessibility** access. If it's missing, HebFix shows an alert that opens
**System Settings → Privacy & Security → Accessibility**. Turn on HebFix there (if it isn't listed,
click **+** and add `/Applications/HebFix.app`). HebFix checks again every time you use it.

The app is not notarized (the build script signs it ad hoc). If macOS blocks it on first launch,
**right-click HebFix.app → Open** and confirm. On macOS 15 and later, use
**System Settings → Privacy & Security → Open Anyway** instead. Every rebuild is a new binary to
macOS, so remove HebFix from the Accessibility list and add it again.

## Hotkey

The default is <kbd>⌃⌥H</kbd> (Control-Option-H). To change it, open **Settings…**, click the
shortcut and press a new combination. It must include ⌘, ⌃ or ⌥; Esc cancels. **Reset** restores
the default. The hotkey is saved in UserDefaults.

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

כתבתם `akuo` במקום "שלום", או `יקךךם` במקום "hello"? מסמנים את הטקסט, לוחצים <kbd>⌃⌥H</kbd>
(Control+Option+H), ו-HebFix מתקן אותו במקום.

- HebFix ממיר לפי המיקום הפיזי של המקשים, בין QWERTY אמריקאי לפריסה העברית התקנית (ת״י 1452),
  כולל סימני פיסוק ואותיות סופיות.
- הכיוון נקבע אוטומטית: טקסט שרובו באותיות לטיניות הופך לעברית, וטקסט שרובו בעברית הופך לאנגלית.
  אחרי ההמרה שפת המקלדת מתחלפת לבד.
- מה שהיה קודם בלוח (clipboard) חוזר אליו אחרי ההדבקה.

**התקנה:** מריצים `scripts/make-app.sh` ומעתיקים את `HebFix.app` לתיקיית Applications. האפליקציה
לא עברה נוטריזציה, אז אם macOS חוסם אותה בפתיחה הראשונה: קליק ימני עליה ← Open. ב-macOS 15 ומעלה:
הגדרות המערכת ← פרטיות ואבטחה ← Open Anyway.

**הרשאות:** כדי להעתיק ולהדביק, HebFix צריך הרשאת נגישות: הגדרות המערכת ← פרטיות ואבטחה ← נגישות,
ומפעילים שם את HebFix.

**קיצור מקשים:** ברירת המחדל היא <kbd>⌃⌥H</kbd>. אפשר לשנות אותו ב-Settings… שבתפריט של HebFix.

</div>
