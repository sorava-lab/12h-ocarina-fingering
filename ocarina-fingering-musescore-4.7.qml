// --------------------------------------------
// MuseScore plugin: 12H Ocarina Fingering
// MuseScore Studio 4.4+ / Qt 6 edition
//
// Based on the original plugin by Bas van der Linden.
// This compatibility edition uses standard Qt Quick Controls 2
// and does not depend on Muse.UiComponents.
// --------------------------------------------

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MuseScore 3.0

MuseScore {
    id: plugin

    menuPath: "Plugins.Ocarina Fingering"
    title: "12H Ocarina Fingering (MuseScore 4.7)"
    version: "1.2.0"
    description: "Add fingering for 12 hole ocarinas to the score."
    thumbnailName: "ocarina-fingering.png"
    categoryCode: "composing-arranging-tools"
    requiresScore: true
    pluginType: "dialog"

    width: 390
    height: 430

    property real xOrg: 0.65
    property real yOrg: 3.5
    property real xOff: 0
    property real yOff: 0
    property real fScale: 1
    property int iPitch: 0

    onRun: {
        txtSize.value = 100
        txtXoff.value = 0
        txtYoff.value = 0
        txtCust.value = 0
    }

    function addFingerings() {
        class FontObject {
            constructor(name, defaultSize, keyList, extrema) {
                this.fontFace = name
                this.defaultSize = defaultSize
                this.keyList = keyList
                this.extrema = extrema || [" ", " "]
            }
        }

        // Night by Noble AC mapping, confirmed against the user's reference chart:
        // A-L = A4 through G#5 (lower register)
        // M-U = A5 through F6 (higher register)
        // The pitch index advances one semitone per character.
        var fonts = [
            new FontObject("Ocarina TwelveH Alpha", 20,
                ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"],
                ["Z", "Y"]),
            new FontObject("OcarinaT12Custom", 20,
                ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"],
                ["Z", "Y"]),
            new FontObject("Open 12 Hole Ocarina 1", 20,
                ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"],
                ["Z", "Y"]),
            new FontObject("Open 12 Hole Ocarina 2", 20,
                ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U"],
                ["Z", "Y"]),
            new FontObject("12 hole taiwanese", 35,
                ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "A"])
        ]

        fScale = txtSize.value / 100
        xOff = txtXoff.value / 10 + xOrg
        yOff = txtYoff.value / 10 + yOrg

        var startStaff
        var endStaff
        var endTick
        var fullScore = false
        var cursor = curScore.newCursor()
        cursor.rewind(1)

        if (!cursor.segment) {
            fullScore = true
            startStaff = 0
            endStaff = curScore.nstaves - 1
        } else {
            startStaff = cursor.staffIdx
            cursor.rewind(2)
            if (cursor.tick == 0) {
                endTick = curScore.lastSegment.tick + 1
            } else {
                endTick = cursor.tick
            }
            endStaff = cursor.staffIdx
        }

        var dFont = fonts[txtFont.currentIndex]
        var pitches = [45, 40, 50, 47, 43, 42]
        var octaves = 1
        if (chkTrue.checked)
            octaves = 3 - txtType.currentIndex

        iPitch = pitches[txtKey.currentIndex] + octaves * 12
        iPitch += txtCust.value

        curScore.startCmd()
        try {
            for (var staff = startStaff; staff <= endStaff; staff++) {
                for (var voice = 0; voice < 4; voice++) {
                    cursor.rewind(1)
                    cursor.voice = voice
                    cursor.staffIdx = staff

                    if (fullScore)
                        cursor.rewind(0)

                    while (cursor.segment && (fullScore || cursor.tick < endTick)) {
                        if (cursor.element && cursor.element.type == Element.CHORD) {
                            var graceChords = cursor.element.graceNotes
                            for (var i = 0; i < graceChords.length; i++) {
                                var graceNotes = graceChords[i].notes
                                cursor.add(noteToText(
                                    -2.5 * (graceChords.length - i) + xOff,
                                    yOff, graceNotes, dFont))
                            }
                            cursor.add(noteToText(xOff, yOff, cursor.element.notes, dFont))
                        }
                        cursor.next()
                    }
                }
            }
        } finally {
            curScore.endCmd()
        }
    }

    function noteToText(offsetX, offsetY, notes, fontObj) {
        var text = newElement(Element.STAFF_TEXT)
        text.autoplace = true
        text.align = 2
        text.placement = 1
        text.offsetY = offsetY
        text.offsetX = offsetX
        text.fontFace = fontObj.fontFace
        text.fontSize = fontObj.defaultSize * fScale
        addFingerText(notes, text, fontObj)
        return text
    }

    function addFingerText(notes, text, fontObj) {
        var tuning = fontObj.keyList
        var lowestPitch = iPitch

        for (var i = 0; i < notes.length; i++) {
            if (typeof notes[i].pitch === "undefined" || notes[i].tieBack)
                return

            if (notes[i].pitch < lowestPitch) {
                text.text = fontObj.extrema[0]
            } else if (notes[i].pitch >= lowestPitch + tuning.length) {
                text.text = fontObj.extrema[1]
            } else if (i === 0) {
                text.text = tuning[notes[i].pitch - lowestPitch]
            } else {
                text.text = tuning[notes[i].pitch - lowestPitch] + "\n" + text.text
            }
        }
    }

    GridLayout {
        anchors.fill: parent
        anchors.margins: 12
        columns: 2
        columnSpacing: 12
        rowSpacing: 8

        Label { text: "Fingering font" }
        ComboBox {
            id: txtFont
            Layout.fillWidth: true
            currentIndex: 0
            model: [
                "Night by Noble AC (Ocarina TwelveH Alpha)",
                "OcarinaT12Custom",
                "Open 12 Hole Ocarina 1",
                "Open 12 Hole Ocarina 2",
                "12 hole taiwanese"
            ]
        }

        Label { text: "Font scale (%)" }
        SpinBox {
            id: txtSize
            from: 1
            to: 1000
            value: 100
            editable: true
            Layout.fillWidth: true
        }

        Label { text: "X-Offset" }
        SpinBox {
            id: txtXoff
            from: -100
            to: 100
            value: 0
            stepSize: 1
            editable: true
            textFromValue: function(value, locale) { return (value / 10).toFixed(1) }
            valueFromText: function(text, locale) { return Math.round(Number(text) * 10) }
            Layout.fillWidth: true
        }

        Label { text: "Y-Offset" }
        SpinBox {
            id: txtYoff
            from: -100
            to: 100
            value: 0
            stepSize: 1
            editable: true
            textFromValue: function(value, locale) { return (value / 10).toFixed(1) }
            valueFromText: function(text, locale) { return Math.round(Number(text) * 10) }
            Layout.fillWidth: true
        }

        Label { text: "Ocarina type" }
        ComboBox {
            id: txtType
            Layout.fillWidth: true
            currentIndex: 1
            model: ["Soprano", "Tenor/alto", "Bass", "Contrabass"]
        }

        Label { text: "Ocarina key" }
        ComboBox {
            id: txtKey
            Layout.fillWidth: true
            currentIndex: 0
            model: ["C", "G", "F", "D", "Bb", "A"]
        }

        CheckBox {
            id: chkTrue
            text: "Use true pitch"
            checked: true
            Layout.columnSpan: 2
        }

        Label { text: "Custom transposition (semitones)" }
        SpinBox {
            id: txtCust
            from: -12
            to: 12
            value: 0
            editable: true
            Layout.fillWidth: true
        }

        Item { Layout.columnSpan: 2; Layout.fillHeight: true }

        RowLayout {
            Layout.columnSpan: 2
            Layout.fillWidth: true
            Button {
                text: "Apply"
                Layout.fillWidth: true
                onClicked: addFingerings()
            }
            Button {
                text: "Undo"
                Layout.fillWidth: true
                onClicked: cmd("undo")
            }
        }
    }
}
