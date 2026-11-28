# HebFix

A free, open-source macOS menu-bar app that fixes text typed in the wrong keyboard layout.
Typed `akuo` when you meant `שלום`, or `יקךךם` when you meant `hello`? Select it, right-click
**Convert Keyboard Layout** (or your Services shortcut), and HebFix converts it in place.

## What it does

- Converts the selected text in apps that support macOS **Services**, **by physical key position**
  between US QWERTY and the Israeli standard Hebrew layout (SI-1452), including punctuation and
  final letters (ך ם ן ף ץ).
- Picks the direction automatically: mostly Latin letters → Hebrew, mostly Hebrew letters → English.
  On a tie, the last letter decides. Text without letters is left alone.
- Keeps digits, spaces, newlines and any other unmapped characters as they are.
- Does **not** change your keyboard input source after convert — you stay on whatever layout you
  already had.
- Lives in the menu bar only (no Dock icon): **Convert Clipboard**, Settings…, Launch at Login, Quit.
- Uses Services for in-place conversion — **no Accessibility**, no Input Monitoring, and never
  approve **System & App Protection Override** (it is not required and must not be used).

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

## How to use

1. Launch **HebFix.app** once so macOS registers the service (`NSUpdateDynamicServices` / `pbs`
   refresh). After that, **Convert Keyboard Layout** should appear under Services / in the
   contextual menu for selected text (enabled by default).
2. **In place (preferred):** select text → right-click → **Convert Keyboard Layout**, or use a
   Services keyboard shortcut if you assigned one.
3. **Optional shortcut:** System Settings → Keyboard → Keyboard Shortcuts → Services → Text →
   **Convert Keyboard Layout** → assign <kbd>⌃⌥H</kbd> (Control-Option-H), or another chord.
   The shortcut is the one you assign there — HebFix does not install its own global hotkey.
4. **Clipboard fallback:** when the front app has no Services support, copy the text (<kbd>⌘C</kbd>),
   choose **Convert Clipboard** from the HebFix menu-bar icon, then paste (<kbd>⌘V</kbd>).

**Launch at Login** (in the HebFix menu) keeps the app running so the service stays available after
restart.

### Honest limitations

Services work in apps that implement the Services menu (most Cocoa apps). Some Electron apps, games,
and terminals may not offer the item — use **Convert Clipboard** there (copy → Convert Clipboard →
paste).

The app is not notarized (the build script signs it ad hoc). If macOS blocks it on first launch,
**right-click HebFix.app → Open** and confirm. On macOS 15 and later, use
**System Settings → Privacy & Security → Open Anyway** instead.

## Menu bar

- **Convert Clipboard** — converts the current clipboard string in place (fallback when Services
  are unavailable).
- **Settings…** — short reminder of right-click / Services shortcut / clipboard fallback, and that
  System & App Protection Override must never be approved.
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

כתבתם `akuo` במקום "שלום", או `יקךךם` במקום "hello"? מסמנים את הטקסט, לוחצים ימין על
**Convert Keyboard Layout** (או על קיצור ה־Services אם הגדרתם), ו-HebFix מתקן אותו במקום.

- HebFix ממיר לפי המיקום הפיזי של המקשים, בין QWERTY אמריקאי לפריסה העברית התקנית (ת״י 1452),
  כולל סימני פיסוק ואותיות סופיות.
- הכיוון נקבע אוטומטית: טקסט שרובו באותיות לטיניות הופך לעברית, וטקסט שרובו בעברית הופך לאנגלית.
  אחרי ההמרה שפת המקלדת **לא** מתחלפת — נשארים על מה שהיה.
- ההמרה במקום עוברת דרך **Services** של macOS — בלי הרשאת נגישות, בלי Input Monitoring, ובלי לאשר
  **System & App Protection Override** (לא נדרש ואסור להשתמש בו).

**התקנה:** מריצים `scripts/make-app.sh` ומעתיקים את `HebFix.app` לתיקיית Applications. האפליקציה
לא עברה נוטריזציה, אז אם macOS חוסם אותה בפתיחה הראשונה: קליק ימני עליה ← Open. ב-macOS 15 ומעלה:
הגדרות המערכת ← פרטיות ואבטחה ← Open Anyway.

**איך משתמשים:**

1. מריצים את HebFix פעם אחת כדי ש־macOS ירשום את ה־service (אחרי זה הפריט אמור להופיע בתפריט
   Services / בקליק ימני).
2. **במקום:** מסמנים טקסט ← קליק ימני ← **Convert Keyboard Layout**, או קיצור Services אם הגדרתם.
3. **קיצור אופציונלי:** הגדרות המערכת ← מקלדת ← Keyboard Shortcuts ← Services ← Text ←
   **Convert Keyboard Layout** ← מקצים למשל <kbd>⌃⌥H</kbd>. HebFix לא מתקין קיצור גלובלי משלו.
4. **גיבוי דרך לוח:** באפליקציות בלי Services — מעתיקים (<kbd>⌘C</kbd>), בוחרים
   **Convert Clipboard** מאייקון HebFix בשורת התפריט, ואז מדביקים (<kbd>⌘V</kbd>).

**Launch at Login** בתפריט HebFix משאיר את האפליקציה זמינה אחרי הפעלה מחדש.

**מגבלות:** Services עובדים באפליקציות שתומכות בהם (רוב אפליקציות Cocoa). בחלק מ־Electron,
משחקים וטרמינלים הפריט לא יופיע — שם משתמשים ב־**Convert Clipboard**.

</div>
