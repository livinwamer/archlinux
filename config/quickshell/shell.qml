import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Widgets

ShellRoot {
    id: root

    // OLED Pitch Black Theme Palette
    readonly property color pitchBlackBarBackground: "#000000"
    readonly property color darkSurface0: "#161616"
    readonly property color darkSurface1: "#2a2a2a"
    readonly property color darkTextPrimary: "#ffffff"
    readonly property color darkTextMuted: "#8e8e93"
    readonly property color darkAlert: "#ff453a"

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

    // --- ANIMATED MODULE ITEM CONTAINER ---
    component ModuleItem : Rectangle {
        id: moduleRoot
        default property alias content: loader.sourceComponent
        property var onClick: null
        property var onDoubleClick: null
        property var onRightClick: null
        property var onRightDoubleClick: null
        property var onScrollUp: null
        property var onScrollDown: null
        property bool isSquare: false

        implicitHeight: 22
        implicitWidth: isSquare ? 22 : (loader.item ? Math.round(loader.item.implicitWidth) + 12 : 22)
        radius: 11
        color: mouse.containsMouse ? root.darkSurface1 : root.darkSurface0
        scale: mouse.pressed ? 0.94 : (mouse.containsMouse ? 1.04 : 1.0)

        Behavior on color { ColorAnimation { duration: 90; easing.type: Easing.OutQuad } }
        Behavior on implicitWidth { NumberAnimation { duration: 110; easing.type: Easing.OutExpo } }
        Behavior on scale { NumberAnimation { duration: 80; easing.type: Easing.OutCubic } }

        Loader {
            id: loader
            anchors.centerIn: parent
            width: moduleRoot.isSquare ? 22 : implicitWidth
            height: 22
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            Timer {
                id: leftTimer
                interval: 250
                repeat: false
                onTriggered: {
                    if (moduleRoot.onClick) moduleRoot.onClick()
                }
            }

            Timer {
                id: rightTimer
                interval: 250
                repeat: false
                onTriggered: {
                    if (moduleRoot.onRightClick) moduleRoot.onRightClick()
                }
            }

            onClicked: (mouseEvent) => {
                if (mouseEvent.button === Qt.LeftButton) {
                    if (moduleRoot.onDoubleClick) {
                        if (leftTimer.running) {
                            leftTimer.stop()
                            moduleRoot.onDoubleClick()
                        } else {
                            leftTimer.restart()
                        }
                    } else if (moduleRoot.onClick) {
                        moduleRoot.onClick()
                    }
                } else if (mouseEvent.button === Qt.RightButton) {
                    if (moduleRoot.onRightDoubleClick) {
                        if (rightTimer.running) {
                            rightTimer.stop()
                            moduleRoot.onRightDoubleClick()
                        } else {
                            rightTimer.restart()
                        }
                    } else if (moduleRoot.onRightClick) {
                        moduleRoot.onRightClick()
                    }
                }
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
        height: 28
        color: root.pitchBlackBarBackground

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 2
            anchors.rightMargin: 2
            spacing: 0

            // LEFT MODULES
            RowLayout {
                spacing: 3
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                // App Launcher
                ModuleItem {
                    isSquare: true
                    onClick: () => root.exec("rofi -show drun")
                    content: Item {
                        anchors.fill: parent
                        Text {
                            anchors.centerIn: parent
                            text: "󰣇"
                            color: root.darkTextPrimary
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }
            }

            // Flex Spacer
            Item { Layout.fillWidth: true }

            // RIGHT MODULES
            RowLayout {
                spacing: 3
                Layout.alignment: Qt.AlignRight | Qt.AlignVCenter

                // System Tray Drawer
                Rectangle {
                    id: trayModule
                    property bool open: false

                    implicitHeight: 22
                    implicitWidth: trayModule.open ? Math.max(22, Math.round(trayContentRow.implicitWidth) + 10) : 22
                    radius: 11
                    clip: true
                    color: trayHoverArea.containsMouse ? root.darkSurface1 : root.darkSurface0
                    scale: trayHoverArea.pressed ? 0.96 : (trayHoverArea.containsMouse ? 1.02 : 1.0)

                    Behavior on color { ColorAnimation { duration: 90; easing.type: Easing.OutQuad } }
                    Behavior on implicitWidth { NumberAnimation { duration: 110; easing.type: Easing.OutExpo } }
                    Behavior on scale { NumberAnimation { duration: 80; easing.type: Easing.OutCubic } }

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
                        interval: 120
                        repeat: false
                        onTriggered: trayModule.open = false
                    }

                    RowLayout {
                        id: trayContentRow
                        anchors.centerIn: parent
                        spacing: trayModule.open ? 6 : 0

                        RowLayout {
                            id: trayContainer
                            spacing: 4
                            clip: true

                            implicitWidth: trayModule.open ? trayRepeater.count * 16 : 0
                            opacity: trayModule.open ? 1 : 0
                            visible: trayModule.open || opacity > 0

                            Behavior on implicitWidth { NumberAnimation { duration: 110; easing.type: Easing.OutExpo } }
                            Behavior on opacity { NumberAnimation { duration: 80 } }

                            Repeater {
                                id: trayRepeater
                                model: SystemTray.items

                                Item {
                                    implicitWidth: 14
                                    implicitHeight: 14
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

                        // Arrow Indicator Icon
                        Item {
                            implicitWidth: 13
                            implicitHeight: 13
                            Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                            Text {
                                anchors.centerIn: parent
                                text: trayModule.open ? "󰅁" : "󰅀"
                                color: root.darkTextPrimary
                                font.pixelSize: 13
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }
                    }
                }

                // Audio Module
                ModuleItem {
                    isSquare: true
                    onClick: () => root.exec("pavucontrol")
                    onRightClick: () => root.exec("pkill pavucontrol")
                    onScrollUp: () => root.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")
                    onScrollDown: () => root.exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")

                    content: Item {
                        anchors.fill: parent
                        Text {
                            anchors.centerIn: parent
                            text: Pipewire.defaultAudioSink?.audio?.muted ? "󰝟" : "󰕾"
                            color: Pipewire.defaultAudioSink?.audio?.muted ? root.darkAlert : root.darkTextPrimary
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }

                // Bluetooth Module
                ModuleItem {
                    isSquare: true
                    onClick: () => root.exec("blueman-manager")
                    onRightClick: () => root.exec("pkill blueman-manager")

                    content: Item {
                        anchors.fill: parent
                        Text {
                            anchors.centerIn: parent
                            text: "󰂯"
                            color: root.darkTextPrimary
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }

                // Power Button Module (Double-click required)
                ModuleItem {
                    isSquare: true
                    onDoubleClick: () => root.exec("systemctl poweroff")
                    onRightDoubleClick: () => root.exec("systemctl reboot")

                    content: Item {
                        anchors.fill: parent
                        Text {
                            anchors.centerIn: parent
                            text: "󰐥"
                            color: root.darkTextPrimary
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }

                // Clock Module
                ModuleItem {
                    id: clockModule
                    isSquare: false
                    property bool showDate: false
                    onClick: () => clockModule.showDate = !clockModule.showDate

                    content: Item {
                        implicitWidth: clockText.implicitWidth
                        implicitHeight: 22
                        Text {
                            id: clockText
                            anchors.centerIn: parent
                            color: root.darkTextPrimary
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.family: "JetBrainsMono Nerd Font"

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
