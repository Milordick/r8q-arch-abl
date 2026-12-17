import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: barRoot
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: 40
    exclusiveZone: 40
    color: "transparent"

    property string clockText: Qt.formatDateTime(new Date(), "HH:mm  •  ddd, dd MMM")
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: barRoot.clockText = Qt.formatDateTime(new Date(), "HH:mm  •  ddd, dd MMM")
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: 12
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.88)
        border.color: Theme.outlineVariant
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            // Launcher button
            Rectangle {
                implicitHeight: 24
                implicitWidth: 64
                radius: 8
                color: Theme.primaryContainer
                Text {
                    anchors.centerIn: parent
                    text: "APPS"
                    color: Theme.fgPrimaryContainer
                    font.pixelSize: 11
                    font.bold: true
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SysInfo.run(["fuzzel"])
                }
            }

            // Workspaces on this monitor
            Row {
                spacing: 4
                Repeater {
                    model: Hyprland.workspaces.values.filter(w => w.monitor && w.monitor.name === barRoot.screen.name)
                    delegate: Rectangle {
                        required property var modelData
                        implicitHeight: 24
                        implicitWidth: 26
                        radius: 8
                        color: modelData.active ? Theme.primary : Theme.surfaceContainer
                        Text {
                            anchors.centerIn: parent
                            text: modelData.id
                            color: modelData.active ? Theme.fgPrimary : Theme.fgSurfaceVariant
                            font.pixelSize: 11
                            font.bold: modelData.active
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.activate()
                        }
                    }
                }
            }

            // Active window title
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: Hyprland.activeToplevel ? Hyprland.activeToplevel.title : (barRoot.screen.name + " Desktop")
                color: Theme.fgSurfaceVariant
                font.pixelSize: 12
            }

            // Center clock
            Text {
                text: barRoot.clockText
                color: Theme.fgSurface
                font.pixelSize: 12
                font.bold: true
            }

            Item { Layout.fillWidth: true }

            // Right system pills
            Row {
                spacing: 6

                Rectangle {
                    implicitHeight: 24
                    implicitWidth: monTxt.implicitWidth + 14
                    radius: 8
                    color: Theme.surfaceContainer
                    Text {
                        id: monTxt
                        anchors.centerIn: parent
                        text: barRoot.screen.name + " " + barRoot.screen.width + "x" + barRoot.screen.height
                        color: Theme.primary
                        font.pixelSize: 11
                        font.bold: true
                    }
                }

                Rectangle {
                    implicitHeight: 24
                    implicitWidth: resTxt.implicitWidth + 14
                    radius: 8
                    color: Theme.surfaceContainer
                    Text {
                        id: resTxt
                        anchors.centerIn: parent
                        text: SysInfo.cpuText + "  " + SysInfo.ramText + "  " + SysInfo.tempText
                        color: Theme.fgSurface
                        font.pixelSize: 11
                    }
                }

                Rectangle {
                    implicitHeight: 24
                    implicitWidth: volTxt.implicitWidth + 14
                    radius: 8
                    color: SysInfo.muted ? Theme.error : Theme.surfaceContainer
                    Text {
                        id: volTxt
                        anchors.centerIn: parent
                        text: SysInfo.volText
                        color: SysInfo.muted ? Theme.background : Theme.fgSurface
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SysInfo.toggleMute()
                        onWheel: wheel => SysInfo.stepVolume(wheel.angleDelta.y)
                    }
                }

                Rectangle {
                    implicitHeight: 24
                    implicitWidth: netTxt.implicitWidth + 14
                    radius: 8
                    color: Theme.surfaceContainer
                    Text {
                        id: netTxt
                        anchors.centerIn: parent
                        text: SysInfo.netText + "  " + SysInfo.batText
                        color: Theme.fgSurface
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
