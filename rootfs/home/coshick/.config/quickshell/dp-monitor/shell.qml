//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: root

    Variants {
        model: Quickshell.screens.filter(s => s.name !== "DSI-1")

        Scope {
            required property var modelData

            PanelWindow {
                screen: modelData
                WlrLayershell.layer: WlrLayer.Background
                WlrLayershell.exclusionMode: ExclusionMode.Ignore
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                color: Theme.background

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Theme.background }
                        GradientStop { position: 1.0; color: Qt.darker(Theme.primaryContainer, 1.8) }
                    }
                }

                Image {
                    anchors.fill: parent
                    source: Theme.wallpaper ? ("file://" + Theme.wallpaper) : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }

                Rectangle {
                    anchors.fill: parent
                    color: Qt.rgba(0, 0, 0, 0.25)
                }
            }

            DesktopBar {
                screen: modelData
            }

            DesktopDock {
                screen: modelData
            }
        }
    }
}
