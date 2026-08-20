import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import Quickshell.Io

ShellRoot {
    id: root

    function exec(cmd) {
        Qt.createQmlObject(`
            import Quickshell.Io
            Process {
                command: ["sh", "-c", "${cmd}"]
                running: true
                onExited: destroy()
            }
        `, Qt.application, "execProcess")
    }

    // --- MID-SIZED SYMMETRICAL MODULE CONTAINER ---
    component ModuleItem : Rectangle {
        id: moduleRoot
        default property alias content: loader.sourceComponent
        property var onClick: null
        property var onRightClick: null
        property var onScrollUp: null
        property var onScrollDown: null

        implicitHeight: 22
        implicitWidth: loader.item ? Math.max(22, Math.round(loader.item.implicitWidth) + 4) : 22
        radius: 11
        color: mouse.containsMouse ? "#222222" : "#0a0a0a"

        Behavior on color { ColorAnimation { duration: 100 } }

        Loader {
            id: loader
            anchors.centerIn: parent
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            onClicked: (mouseEvent) => {
                if (mouseEvent.button === Qt.LeftButton && moduleRoot.onClick) moduleRoot.onClick()
                if (mouseEvent.button === Qt.RightButton && moduleRoot.onRightClick) moduleRoot.onRightClick()
            }

            onWheel: (wheel) => {
                if (wheel.angleDelta.y > 0 && moduleRoot.onScrollUp) moduleRoot.onScrollUp()
                if (wheel.angleDelta.y < 0 && moduleRoot.onScrollDown) moduleRoot.onScrollDown()
            }
        }
    }

    // --- MAIN BAR WINDOW ---
    PanelWindow {
        id: panel
        anchors {
            top: true
            left: true
            right: true
        }
        height: 26
        color: "#000000"

        // ================= BAR CONTENTS =================
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            spacing: 0

            // LEFT MODULES
            RowLayout {
                spacing: 1
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                ModuleItem {
                    onClick: () => root.exec("rofi -show drun")
                    content: Item {
                        implicitWidth: 22
                        implicitHeight: 22
                        Text {
                            anchors.centerIn: parent
                            text: "󰣇"
                            color: "#ffffff"
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }
            }

            // Flex Spacer between Left and Right sides
            Item { Layout.fillWidth: true }

            // RIGHT MODULES
            RowLayout {
                spacing: 1
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                // System Tray Drawer
                Rectangle {
                    id: trayModule
                    property bool open: false

                    implicitHeight: 22
                    implicitWidth: Math.round(trayContentRow.implicitWidth) + 8
                    radius: 11
                    clip: true
                    color: trayHoverArea.containsMouse ? "#222222" : "#0a0a0a"

                    Behavior on color { ColorAnimation { duration: 100 } }
                    Behavior on implicitWidth { NumberAnimation { duration: 140; easing.type: Easing.OutExpo } }

                    MouseArea {
                        id: trayHoverArea
                        anchors.fill: parent
                        hoverEnabled: true

                        onEntered: {
                            closeTimer.stop()
                            trayModule.open = true
                        }
                        onExited: closeTimer.restart()
                    }

                    Timer {
                        id: closeTimer
                        interval: 150
                        repeat: false
                        onTriggered: trayModule.open = false
                    }

                    RowLayout {
                        id: trayContentRow
                        anchors.centerIn: parent
                        spacing: 4

                        RowLayout {
                            id: trayContainer
                            spacing: 2

                            implicitWidth: trayModule.open ? trayRepeater.count * 18 : 0
                            opacity: trayModule.open ? 1 : 0
                            scale: trayModule.open ? 1 : 0.8

                            Behavior on implicitWidth { NumberAnimation { duration: 140; easing.type: Easing.OutExpo } }
                            Behavior on opacity { NumberAnimation { duration: 100 } }
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }

                            Repeater {
                                id: trayRepeater
                                model: SystemTray.items

                                Item {
                                    implicitWidth: 16
                                    implicitHeight: 16
                                    Layout.alignment: Qt.AlignVCenter

                                    IconImage {
                                        anchors.centerIn: parent
                                        width: 13
                                        height: 13
                                        source: modelData.icon ?? ""
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => {
                                            if (mouse.button === Qt.LeftButton) modelData.activate()
                                            else if (mouse.button === Qt.RightButton) modelData.secondaryActivate()
                                        }
                                    }
                                }
                            }
                        }

                        Item {
                            implicitWidth: trayModule.open ? 16 : 22
                            implicitHeight: 22

                            Text {
                                anchors.centerIn: parent
                                text: trayModule.open ? "󰅁" : "󰅀"
                                color: "#ffffff"
                                font.pixelSize: 11
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }
                    }
                }

                // Audio Module
                ModuleItem {
                    onClick: () => root.exec("pavucontrol")
                    onRightClick: () => root.exec("pkill pavucontrol")
                    onScrollUp: () => root.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")
                    onScrollDown: () => root.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")

                    content: Item {
                        implicitWidth: 22
                        implicitHeight: 22
                        Text {
                            anchors.centerIn: parent
                            text: Pipewire.defaultAudioSink?.audio?.muted ? "󰝟" : "󰕾"
                            color: "#ffffff"
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }

                // Bluetooth Module
                ModuleItem {
                    onClick: () => root.exec("blueman-manager")
                    onRightClick: () => root.exec("pkill blueman-manager")

                    content: Item {
                        implicitWidth: 22
                        implicitHeight: 22
                        Text {
                            anchors.centerIn: parent
                            text: "󰂯"
                            color: "#ffffff"
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }

                // Spacer between Bluetooth & Clock
                Item { implicitWidth: 5 }

                // Clock Module
                ModuleItem {
                    id: clockModule
                    property bool showDate: false
                    onClick: () => clockModule.showDate = !clockModule.showDate

                    content: Item {
                        implicitWidth: Math.round(clockText.implicitWidth) + 4
                        implicitHeight: 22

                        Text {
                            id: clockText
                            anchors.centerIn: parent
                            color: "#ffffff"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.family: "Inter"

                            function updateDisplay() {
                                let fmt = clockModule.showDate ? "MMM d, dddd" : "hh:mm AP"
                                clockText.text = Qt.formatDateTime(new Date(), fmt)
                            }

                            Connections {
                                target: clockModule
                                function onShowDateChanged() { clockText.updateDisplay() }
                            }

                            Timer {
                                interval: 1000
                                running: true
                                repeat: true
                                triggeredOnStart: true
                                onTriggered: clockText.updateDisplay()
                            }
                        }
                    }
                }
            }
        }
    }
}
