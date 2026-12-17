import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.common.widgets

Rectangle {
    id: kbdRoot
    required property var context
    property bool shifted: false
    property bool symbols: false

    width: Math.min(parent ? parent.width - 12 : 420, 480)
    height: 224
    radius: Appearance.rounding.large
    color: Appearance.colors.colLayer1
    border.width: 1
    border.color: Appearance.colors.colLayer0Border

    function pressChar(ch) {
        context.resetClearTimer();
        context.currentText += ch;
        if (shifted && !symbols) shifted = false;
    }

    function backspace() {
        context.resetClearTimer();
        if (context.currentText.length > 0) {
            context.currentText = context.currentText.slice(0, -1);
        }
    }

    readonly property var row1: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
    readonly property var row2Alpha: ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
    readonly property var row3Alpha: ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
    readonly property var row4Alpha: ["z", "x", "c", "v", "b", "n", "m"]
    readonly property var row2Sym: ["!", "@", "#", "$", "%", "^", "&", "*", "(", ")"]
    readonly property var row3Sym: ["-", "_", "=", "+", "[", "]", "{", "}", "\\"]
    readonly property var row4Sym: [";", ":", "'", "\"", ",", "<", ">"]

    component KbdKey: Rectangle {
        id: keyRect
        property string label: ""
        property bool special: false
        property bool primary: false
        property bool activeMod: false
        signal tapped()

        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: Appearance.rounding.small
        color: primary ? Appearance.colors.colPrimary
             : activeMod ? Appearance.colors.colSecondaryContainer
             : mouseArea.pressed ? Appearance.colors.colLayer2Active
             : special ? Appearance.colors.colLayer2
             : Appearance.colors.colLayer0

        StyledText {
            anchors.centerIn: parent
            text: keyRect.label
            font.pixelSize: 16
            font.weight: (keyRect.special || keyRect.primary) ? Font.Medium : Font.Normal
            color: keyRect.primary ? Appearance.colors.colOnPrimary
                 : keyRect.activeMod ? Appearance.colors.colOnSecondaryContainer
                 : Appearance.colors.colOnLayer1
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            onPressed: keyRect.tapped()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 6
        spacing: 5

        // Row 1: numbers
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4
            Repeater {
                model: kbdRoot.row1
                delegate: KbdKey {
                    required property string modelData
                    label: modelData
                    onTapped: kbdRoot.pressChar(modelData)
                }
            }
        }

        // Row 2
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4
            Repeater {
                model: kbdRoot.symbols ? kbdRoot.row2Sym : kbdRoot.row2Alpha
                delegate: KbdKey {
                    required property string modelData
                    label: (!kbdRoot.symbols && kbdRoot.shifted) ? modelData.toUpperCase() : modelData
                    onTapped: kbdRoot.pressChar(label)
                }
            }
        }

        // Row 3
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            spacing: 4
            Repeater {
                model: kbdRoot.symbols ? kbdRoot.row3Sym : kbdRoot.row3Alpha
                delegate: KbdKey {
                    required property string modelData
                    label: (!kbdRoot.symbols && kbdRoot.shifted) ? modelData.toUpperCase() : modelData
                    onTapped: kbdRoot.pressChar(label)
                }
            }
        }

        // Row 4
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4
            KbdKey {
                Layout.preferredWidth: 1.4
                label: kbdRoot.symbols ? "~`" : "⇧"
                special: true
                activeMod: kbdRoot.shifted && !kbdRoot.symbols
                onTapped: {
                    if (kbdRoot.symbols) kbdRoot.pressChar("~");
                    else kbdRoot.shifted = !kbdRoot.shifted;
                }
            }
            Repeater {
                model: kbdRoot.symbols ? kbdRoot.row4Sym : kbdRoot.row4Alpha
                delegate: KbdKey {
                    required property string modelData
                    label: (!kbdRoot.symbols && kbdRoot.shifted) ? modelData.toUpperCase() : modelData
                    onTapped: kbdRoot.pressChar(label)
                }
            }
            KbdKey {
                Layout.preferredWidth: 1.4
                label: "⌫"
                special: true
                onTapped: kbdRoot.backspace()
            }
        }

        // Row 5: ?123, space, ., /, Enter
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 4
            KbdKey {
                Layout.preferredWidth: 1.5
                label: kbdRoot.symbols ? "ABC" : "?123"
                special: true
                onTapped: kbdRoot.symbols = !kbdRoot.symbols
            }
            KbdKey {
                Layout.preferredWidth: 1.0
                label: "/"
                special: true
                onTapped: kbdRoot.pressChar("/")
            }
            KbdKey {
                Layout.preferredWidth: 3.5
                label: "Space"
                onTapped: kbdRoot.pressChar(" ")
            }
            KbdKey {
                Layout.preferredWidth: 1.0
                label: "."
                onTapped: kbdRoot.pressChar(".")
            }
            KbdKey {
                Layout.preferredWidth: 1.8
                label: "Enter"
                primary: true
                onTapped: kbdRoot.context.tryUnlock(false)
            }
        }
    }
}
