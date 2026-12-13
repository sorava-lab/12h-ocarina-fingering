# 12 Hole Ocarina Fingering
A MuseScore 4 plugin to add 12 hole ocarina fingerings, either for the selection or the whole score.
Fingerings are added for every note in the chord, including grace notes (although the spacing for those might not be great).

You can use one of a number of fonts. I have supplied my own free font Ocarina TwelveH Alpha, but support for these free fonts is also built in:
- "OcarinaT12Custom", source: https://theocarinanetwork.com/ocarina-tab-font-t16286.html
- "Open 12 Hole Ocarina 1" and "Open 12 Hole Ocarina 2", source: https://github.com/panzi/ocarina_tabs
- "12 hole taiwanese", source: https://theocarinanetwork.com/ray-39-s-12-hole-and-double-ac-ocarina-tab-font-fo-t23228.html

Support for commercial fonts from Songbird and Whirlwindpress might be added later.

There are two versions supplied: The original one for MuseScore 4 before 4.4 (labeled as old), and a new version for MuseScore 4.4

## MuseScore Studio 4.7.8 (Qt 6) compatibility edition

A separate compatibility candidate is provided as `ocarina-fingering-musescore-4.7.qml`.

- Uses Qt 6 versionless imports for `QtQuick`, `QtQuick.Controls`, and `QtQuick.Layouts`.
- Uses standard Qt Quick Controls instead of `Muse.UiComponents`.
- Keeps the original fingering/pitch-mapping approach and score traversal.
- The two original QML files are retained unchanged.

### Installation for MuseScore Studio 4.7.8

1. Close MuseScore Studio.
2. In your MuseScore Plugins folder, keep a backup of the two original QML files outside that folder.
3. Copy only `ocarina-fingering-musescore-4.7.qml` into the Plugins folder. Do not copy the two original QML files alongside it for this test.
4. Reopen MuseScore, open **Plugins → Manage Plugins**, enable **12H Ocarina Fingering (MuseScore 4.7)**, and run it with a score open.

**Testing status:** This candidate has not yet been run inside MuseScore Studio 4.7.8. The first test should confirm that the settings dialog opens; then test applying fingerings to a short duplicate score before using it on an important score.
