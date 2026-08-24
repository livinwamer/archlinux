import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Widgets

ShellRoot {
    id: root

    // OLED Pitch Black Theme Palette
    readonly property color pitchBlackBarBackground: "#000000" // Pure Pitch Black
    readonly property color darkSurface0: "#161616"            // Dark module surface
    readonly property color darkSurface1: "#2a2a2a"            // Hover module surface
    readonly property color darkTextPrimary: "#ffffff"         // Pure white text/icons
    readonly property color darkTextMuted: "#8e8e93"           // Subtle muted grey
    readonly property color darkAlert: "#ff453a"               // Alert red for muted audio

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
        property var onRightClick: null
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
        height: 28
        color: root.pitchBlackBarBackground

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            spacing: 0

            // LEFT MODULES
            RowLayout {
                spacing: 5
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                // App Launcher
                ModuleItem {
                    isSquare: true
                    onClick: () => root.exec("rofi -show drun")
                    content: Text {
                        text: "󰣇"
                        color: root.darkTextPrimary
                        font.pixelSize: 13
                        font.family: "JetBrainsMono Nerd Font"
                    }
                }
            }

            // Flex Spacer
            Item { Layout.fillWidth: true }

            // RIGHT MODULES
            RowLayout {
                spacing: 5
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

                            implicitWidth: trayModule.open ? trayRepeater.count * 18 : 0
                            opacity: trayModule.open ? 1 : 0
                            visible: trayModule.open || opacity > 0

                            Behavior on implicitWidth { NumberAnimation { duration: 110; easing.type: Easing.OutExpo } }
                            Behavior on opacity { NumberAnimation { duration: 80 } }

                            Repeater {
                                id: trayRepeater
                                model: SystemTray.items

                                Item {
                                    implicitWidth: 16
                                    implicitHeight: 16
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

                        // Arrow Indicator Icon
                        Text {
                            text: trayModule.open ? "󰅁" : "󰅀"
                            color: root.darkTextMuted
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                            Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter

                            Behavior on color { ColorAnimation { duration: 90 } }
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

                    content: Text {
                        text: Pipewire.defaultAudioSink?.audio?.muted ? "󰝟" : "󰕾"
                        color: Pipewire.defaultAudioSink?.audio?.muted ? root.darkAlert : root.darkTextPrimary
                        font.pixelSize: 13
                        font.family: "JetBrainsMono Nerd Font"
                    }
                }

                // Bluetooth Module
                ModuleItem {
                    isSquare: true
                    onClick: () => root.exec("blueman-manager")
                    onRightClick: () => root.exec("pkill blueman-manager")

                    content: Text {
                        text: "󰂯"
                        color: root.darkTextPrimary
                        font.pixelSize: 13
                        font.family: "JetBrainsMono Nerd Font"
                    }
                }

                // Clock Module
                ModuleItem {
                    id: clockModule
                    isSquare: false
                    property bool showDate: false
                    onClick: () => clockModule.showDate = !clockModule.showDate

                    content: Text {
                        id: clockText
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
