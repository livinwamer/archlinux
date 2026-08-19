import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import Quickshell.Io

ShellRoot {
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
        id: root
        default property alias content: loader.sourceComponent
        property var onClick: null
        property var onRightClick: null
        property var onScrollUp: null
        property var onScrollDown: null

        implicitHeight: 26
        implicitWidth: loader.item ? Math.max(26, loader.item.implicitWidth + 2) : 26
        radius: 13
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
                if (mouseEvent.button === Qt.LeftButton && root.onClick) root.onClick()
                if (mouseEvent.button === Qt.RightButton && root.onRightClick) root.onRightClick()
            }

            onWheel: (wheel) => {
                if (wheel.angleDelta.y > 0 && root.onScrollUp) root.onScrollUp()
                if (wheel.angleDelta.y < 0 && root.onScrollDown) root.onScrollDown()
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
        height: 30
        color: "#000000"

        // ================= MINIMALIST NON-DISTRACTING WORKSPACES =================
        Rectangle {
            anchors.centerIn: parent
            height: 22
            implicitWidth: wsRow.implicitWidth + 8
            radius: 11
            color: "#0a0a0c"
            z: 10

            MouseArea {
                anchors.fill: parent
                onWheel: (wheel) => {
                    if (wheel.angleDelta.y > 0) Hyprland.dispatch("workspace e-1")
                    else if (wheel.angleDelta.y < 0) Hyprland.dispatch("workspace e+1")
                }
            }

            Row {
                id: wsRow
                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    model: {
                        let list = []
                        if (Hyprland.workspaces && Hyprland.workspaces.values) {
                            let values = Hyprland.workspaces.values
                            for (let i = 0; i < values.length; i++) {
                                list.push(values[i])
                            }
                        }
                        return list.sort((a, b) => a.id - b.id)
                    }

                    Rectangle {
                        id: wsPill
                        property bool isActive: Hyprland.focusedWorkspace?.id === modelData.id

                        width: 20
                        height: 18
                        radius: 4
                        color: itemMouse.containsMouse ? "#1a1a1e" : "transparent"

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottomMargin: 2
                            width: wsPill.isActive ? 12 : 0
                            height: 2
                            radius: 1
                            color: "#ffffff"

                            Behavior on width { NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
                        }

                        Text {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: wsPill.isActive ? -1 : 0
                            text: modelData.id
                            color: wsPill.isActive ? "#ffffff" : (itemMouse.containsMouse ? "#cccccc" : "#55555e")
                            font.pixelSize: 10
                            font.weight: wsPill.isActive ? Font.Medium : Font.Normal
                            font.family: "Inter"

                            Behavior on color { ColorAnimation { duration: 100 } }
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Hyprland.dispatch(`workspace ${modelData.id}`)
                        }
                    }
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            spacing: 0

            // ================= LEFT MODULES =================
            RowLayout {
                spacing: 1
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                ModuleItem {
                    onClick: () => exec("rofi -show drun")
                    content: Item {
                        implicitWidth: 26
                        implicitHeight: 26
                        Text {
                            anchors.centerIn: parent
                            text: "󰣇"
                            color: "#ffffff"
                            font.pixelSize: 12
                            font.family: "JetBrains Mono Nerd Font"
                        }
                    }
                }
            }

            // Spacer
            Item { Layout.fillWidth: true }

            // ================= RIGHT MODULES =================
            RowLayout {
                spacing: 1
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                // SYSTEM TRAY DRAWER
                Rectangle {
                    id: trayModule
                    property bool open: false

                    implicitHeight: 26
                    implicitWidth: trayContentRow.implicitWidth + 8
                    radius: 13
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

                            implicitWidth: trayModule.open ? trayRepeater.count * 20 : 0
                            opacity: trayModule.open ? 1 : 0
                            scale: trayModule.open ? 1 : 0.8

                            Behavior on implicitWidth { NumberAnimation { duration: 140; easing.type: Easing.OutExpo } }
                            Behavior on opacity { NumberAnimation { duration: 100 } }
                            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }

                            Repeater {
                                id: trayRepeater
                                model: SystemTray.items

                                Item {
                                    implicitWidth: 18
                                    implicitHeight: 18
                                    Layout.alignment: Qt.AlignVCenter

                                    IconImage {
                                        anchors.centerIn: parent
                                        width: 14
                                        height: 14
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
                            implicitWidth: trayModule.open ? 18 : 26
                            implicitHeight: 26

                            Text {
                                anchors.centerIn: parent
                                text: trayModule.open ? "󰅁" : "󰅀"
                                color: "#ffffff"
                                font.pixelSize: 12
                                font.family: "JetBrains Mono Nerd Font"
                            }
                        }
                    }
                }

                // Audio Module
                ModuleItem {
                    onClick: () => exec("pavucontrol")
                    onRightClick: () => exec("pkill pavucontrol")
                    onScrollUp: () => exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")
                    onScrollDown: () => exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")

                    content: Item {
                        implicitWidth: 26
                        implicitHeight: 26
                        Text {
                            anchors.centerIn: parent
                            text: Pipewire.defaultAudioSink?.audio?.muted ? "󰟎" : "󰋋"
                            color: "#ffffff"
                            font.pixelSize: 12
                            font.family: "JetBrains Mono Nerd Font"
                        }
                    }
                }

                // Bluetooth Module
                ModuleItem {
                    onClick: () => exec("blueman-manager")
                    onRightClick: () => exec("pkill blueman-manager")

                    content: Item {
                        implicitWidth: 26
                        implicitHeight: 26
                        Text {
                            anchors.centerIn: parent
                            text: "󰂯"
                            color: "#ffffff"
                            font.pixelSize: 12
                            font.family: "JetBrains Mono Nerd Font"
                        }
                    }
                }

                // Dedicated Gap Spacer between Bluetooth and Clock
                Item { implicitWidth: 6 }

                // Clock Module
                ModuleItem {
                    id: clockModule
                    property bool showDate: false
                    onClick: () => clockModule.showDate = !clockModule.showDate

                    content: Item {
                        implicitWidth: clockText.implicitWidth
                        implicitHeight: 26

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
