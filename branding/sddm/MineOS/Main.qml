import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#0E1210"

    // Palette tokens
    readonly property string grass: "#7CB342"
    readonly property string grassLight: "#9CCC65"
    readonly property string grassDark: "#558B2F"
    readonly property string dirt: "#8D6E63"
    readonly property string dirtDark: "#5D4037"
    readonly property string panel: "#161B18"
    readonly property string surface: "#1D2420"
    readonly property string text: "#E8F0E6"
    readonly property string accent: "#A5D66A"

    // Ambient background: subtle pixel block pattern
    Canvas {
        anchors.fill: parent
        opacity: 0.18
        onPaint: {
            var ctx = getContext("2d");
            ctx.fillStyle = "#0E1210";
            ctx.fillRect(0, 0, width, height);
            ctx.strokeStyle = "#A5D66A";
            ctx.lineWidth = 1;
            ctx.globalAlpha = 0.18;
            var step = 48;
            for (var x = 0; x <= width; x += step) {
                ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke();
            }
            for (var y = 0; y <= height; y += step) {
                ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke();
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0E1210" }
            GradientStop { position: 1.0; color: "#161B18" }
        }
        opacity: 0.85
    }

    // Header with logo and tagline
    Column {
        anchors.top: parent.top
        anchors.topMargin: Math.max(40, root.height * 0.07)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "MineOS"
            color: root.text
            font.pixelSize: 64
            font.bold: true
            font.family: "Sans Serif"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "0.1 \"Grass Block\""
            color: root.accent
            font.pixelSize: 18
            font.family: "Sans Serif"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Baue dein Desktop. Block für Block."
            color: root.grassLight
            font.pixelSize: 16
            font.family: "Sans Serif"
        }
    }

    // Login panel
    Rectangle {
        id: panelBox
        width: Math.min(460, root.width * 0.86)
        height: 400
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 40
        radius: 8
        color: root.panel
        border.color: root.grassDark
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 28
            spacing: 14

            Text {
                Layout.fillWidth: true
                text: "Willkommen zurück"
                color: root.text
                font.pixelSize: 24
                font.bold: true
                font.family: "Sans Serif"
                horizontalAlignment: Text.AlignHCenter
            }

            ComboBox {
                id: userCombo
                Layout.fillWidth: true
                model: userModel
                textRole: "name"
                currentIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
                font.pixelSize: 16
                background: Rectangle {
                    color: root.surface
                    border.color: root.grassDark
                    border.width: 1
                    radius: 4
                }
                contentItem: Text {
                    text: userCombo.displayText
                    color: root.text
                    font.pixelSize: 16
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 8
                }
                popup.background: Rectangle { color: root.surface; border.color: root.grassDark }
                onActivated: {
                    if (userCombo.currentIndex >= 0) {
                        sddm.currentUser = userCombo.currentText;
                    }
                }
                Component.onCompleted: {
                    if (userCombo.currentIndex >= 0 && userCombo.model) {
                        sddm.currentUser = userCombo.currentText;
                    }
                }
            }

            TextField {
                id: passwordField
                Layout.fillWidth: true
                placeholderText: "Passwort"
                echoMode: TextInput.Password
                color: root.text
                placeholderTextColor: "#8D9A88"
                font.pixelSize: 16
                padding: 10
                background: Rectangle {
                    color: root.surface
                    border.color: root.accent
                    border.width: 1
                    radius: 4
                }
                onAccepted: loginButton.clicked()
            }

            Button {
                id: loginButton
                Layout.fillWidth: true
                height: 44
                text: "Anmelden  →"
                font.pixelSize: 16
                font.bold: true
                contentItem: Text {
                    text: loginButton.text
                    color: "#0E1210"
                    font.pixelSize: 16
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: loginButton.hovered ? root.grassLight : root.grass
                    radius: 4
                }
                onClicked: {
                    if (userCombo.currentIndex >= 0) {
                        sddm.currentUser = userCombo.currentText;
                    }
                    sddm.login(sddm.currentUser, passwordField.text, sessionCombo.currentIndex);
                }
            }

            ComboBox {
                id: sessionCombo
                Layout.fillWidth: true
                model: sessionModel
                textRole: "name"
                currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                font.pixelSize: 14
                background: Rectangle {
                    color: root.surface
                    border.color: root.grassDark
                    border.width: 1
                    radius: 4
                }
                contentItem: Text {
                    text: sessionCombo.displayText
                    color: root.text
                    font.pixelSize: 14
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 8
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    id: rebootButton
                    Layout.fillWidth: true
                    text: "Neustart"
                    font.pixelSize: 13
                    onClicked: sddm.reboot()
                    background: Rectangle { color: root.surface; border.color: root.dirt; radius: 4 }
                    contentItem: Text { text: rebootButton.text; color: root.text; horizontalAlignment: Text.AlignHCenter }
                }
                Button {
                    id: shutdownButton
                    Layout.fillWidth: true
                    text: "Herunterfahren"
                    font.pixelSize: 13
                    onClicked: sddm.shutdown()
                    background: Rectangle { color: root.surface; border.color: root.dirt; radius: 4 }
                    contentItem: Text { text: shutdownButton.text; color: root.text; horizontalAlignment: Text.AlignHCenter }
                }
            }
        }
    }

    // Clock
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 36
        spacing: 2

        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.text
            font.pixelSize: 34
            font.bold: true
            font.family: "Sans Serif"
            text: Qt.formatTime(new Date(), "hh:mm:ss")
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.accent
            font.pixelSize: 15
            font.family: "Sans Serif"
            text: Qt.formatDate(new Date(), "dddd, dd. MMMM yyyy")
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm:ss")
    }

    // Keyboard focus: password first
    Component.onCompleted: passwordField.forceActiveFocus()
}
