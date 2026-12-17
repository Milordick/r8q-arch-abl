import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: dockRoot
    anchors {
        bottom: true
    }
    implicitHeight: 54
    implicitWidth: dockRow.implicitWidth + 28
    exclusiveZone: 58
    color: "transparent"

    property var pinned: [
        { label: "Files", cmd: ["dolphin"] },
        { label: "Term", cmd: ["kitty"] },
        { label: "TG", cmd: ["materialgram"] },
        { label: "Apps", cmd: ["fuzzel"] }
    ]

    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: 6
        radius: 16
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.90)
        border.color: Theme.outlineVariant
        border.width: 1

        RowLayout {
            id: dockRow
            anchors.centerIn: parent
            spacing: 8

            Repeater {
                model: dockRoot.pinned
                delegate: Rectangle {
                    required property var modelData
                    implicitHeight: 34
                    implicitWidth: btnTxt.implicitWidth + 18
                    radius: 10
                    color: ma.containsMouse ? Theme.primaryContainer : Theme.surfaceContainer
                    Text {
                        id: btnTxt
                        anchors.centerIn: parent
                        text: modelData.label
                        color: ma.containsMouse ? Theme.fgPrimaryContainer : Theme.fgSurface
                        font.pixelSize: 12
                        font.bold: true
                    }
                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SysInfo.run(modelData.cmd)
                    }
                }
            }

            Rectangle {
                width: 1
                height: 22
                color: Theme.outlineVariant
            }

            // Running windows switcher
            Repeater {
                model: ToplevelManager.toplevels
                delegate: Rectangle {
                    required property var modelData
                    implicitHeight: 34
                    implicitWidth: Math.min(140, winTxt.implicitWidth + 16)
                    radius: 10
                    color: modelData.activated ? Theme.primary : Theme.surfaceContainer
                    Text {
                        id: winTxt
                        anchors.centerIn: parent
                        width: parent.width - 12
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData.appId || modelData.title || "App"
                        color: modelData.activated ? Theme.fgPrimary : Theme.fgSurfaceVariant
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.activate()
                    }
                }
            }

            Rectangle {
                implicitHeight: 34
                implicitWidth: mirTxt.implicitWidth + 16
                radius: 10
                color: SysInfo.mirrorMode ? Theme.primary : Theme.surfaceContainer
                Text {
                    id: mirTxt
                    anchors.centerIn: parent
                    text: SysInfo.mirrorMode ? "Mirror" : "Extend"
                    color: SysInfo.mirrorMode ? Theme.fgPrimary : Theme.primary
                    font.pixelSize: 11
                    font.bold: true
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SysInfo.toggleMirror(dockRoot.screen.name)
                }
            }
        }
    }
}
