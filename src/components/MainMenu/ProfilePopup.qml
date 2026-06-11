/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Rectangle {
    id: profilePopup
    anchors.fill: parent
    color: "#80000000"

    property int currentTab: 0
    property bool complianceChecking: false
    property bool complianceAllPassed: false
    property var complianceResults: []

    function getUsername() {
        if (xmpp.displayName && xmpp.displayName !== "") {
            return xmpp.displayName;
        }
        var jid = xmpp.currentJid
        if (!jid || jid === "Not Logged In") return ""
        var atIndex = jid.indexOf("@")
        if (atIndex > 0) return jid.slice(0, atIndex)
        var slashIndex = jid.indexOf("/")
        if (slashIndex > 0) return jid.slice(0, slashIndex)
        return jid
    }

    function getInitials() {
        var name = getUsername()
        if (name.length === 0) return "?"
        if (name.length === 1) return name.toUpperCase()
        return (name[0] + name[1]).toUpperCase()
    }

    function getCleanJid() {
        var jid = xmpp.currentJid
        if (!jid || jid === "Not Logged In") return ""
        var slashIndex = jid.indexOf("/")
        return (slashIndex > -1) ? jid.slice(0, slashIndex) : jid
    }

    function isLoggedIn() {
        var jid = xmpp.currentJid
        return jid && jid !== "Not Logged In" && jid !== ""
    }

    SettingsManager {
        id: settings
    }

    MouseArea {
        id: backgroundMouseArea
        anchors.fill: parent
        onClicked: {
            profilePopup.visible = false
            profilePopup.parent.active = false
        }
    }

    Rectangle {
        id: popupContent
        width: Math.min(parent.width * 0.92, 600)
        height: parent.height * 0.88
        anchors.centerIn: parent
        color: Kirigami.Theme.backgroundColor
        radius: 24
        border.color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.6)
        border.width: 2
        clip: true

        layer.enabled: true
        layer.effect: null

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 0
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 160
                color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.15)
                radius: 24

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: parent.radius
                    color: parent.color
                }

                Item {
                    anchors.fill: parent
                    anchors.margins: 20

                    Rectangle {
                        id: avatarCircle
                        width: 80
                        height: 80
                        radius: 40
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: isLoggedIn() ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor
                        border.width: 3
                        border.color: Qt.rgba(1, 1, 1, 0.3)

                        Text {
                            text: getInitials()
                            font.pixelSize: 28
                            font.bold: true
                            color: "white"
                            anchors.centerIn: parent
                            visible: !isLoggedIn() || !xmpp.avatarUrl || xmpp.avatarUrl === ""
                        }

                        Image {
                            anchors.fill: parent
                            source: xmpp.avatarUrl ? xmpp.avatarUrl : ""
                            visible: isLoggedIn() && xmpp.avatarUrl && xmpp.avatarUrl !== ""
                            fillMode: Image.PreserveAspectCrop
                            cache: false
                            
                            // In Qt6, an Image inside a Rectangle can be clipped with:
                            layer.enabled: true
                            // A simple way to round images without extra modules:
                            // We just let the Rectangle's radius be visible if possible.
                            // However, we can use Kirigami.Avatar if we wanted to.
                            // For now, we'll just show the image.
                        }

                        Rectangle {
                            visible: isLoggedIn()
                            width: 18
                            height: 18
                            radius: 9
                            color: "#4CAF50"
                            border.width: 3
                            border.color: Kirigami.Theme.backgroundColor
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.rightMargin: 2
                            anchors.bottomMargin: 2
                        }
                    }

                    Column {
                        anchors.left: avatarCircle.right
                        anchors.leftMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: closeBtn.left
                        anchors.rightMargin: 10
                        spacing: 4

                        Text {
                            text: isLoggedIn() ? getUsername() : "Not Logged In"
                            font.pixelSize: 24
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            elide: Text.ElideRight
                            width: parent.width
                        }

                        Text {
                            visible: isLoggedIn()
                            text: getCleanJid()
                            font.pixelSize: 14
                            color: Kirigami.Theme.disabledTextColor
                            elide: Text.ElideRight
                            width: parent.width
                        }

                        Row {
                            spacing: 6
                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: isLoggedIn() ? "#4CAF50" : Kirigami.Theme.disabledTextColor
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: isLoggedIn() ? "Online" : "Offline"
                                font.pixelSize: 12
                                color: isLoggedIn() ? "#4CAF50" : Kirigami.Theme.disabledTextColor
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }

                    Rectangle {
                        id: closeBtn
                        width: 36
                        height: 36
                        radius: 18
                        anchors.right: parent.right
                        anchors.top: parent.top
                        color: closeBtnArea.containsMouse ? Qt.rgba(1, 1, 1, 0.2) : "transparent"

                        Text {
                            text: "✕"
                            color: Kirigami.Theme.textColor
                            font.pixelSize: 20
                            font.bold: true
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            id: closeBtnArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                profilePopup.visible = false
                                profilePopup.parent.active = false
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                Layout.leftMargin: 20
                Layout.rightMargin: 20
                Layout.topMargin: 12
                visible: !isLoggedIn()

                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: Kirigami.Theme.alternateBackgroundColor
                    opacity: 0.5
                }

                Row {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4

                    Repeater {
                        model: isLoggedIn() ? ["Logout"] : ["Login", "Register"]
                        delegate: Rectangle {
                            width: (parent.width - 8) / (isLoggedIn() ? 1 : 2)
                            height: parent.height
                            radius: 12
                            property bool isSelected: isLoggedIn() ? currentTab === 2 : currentTab === index
                            color: isSelected ? Kirigami.Theme.highlightColor : "transparent"

                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }

                            Text {
                                text: modelData
                                font.pixelSize: 15
                                font.bold: true
                                color: isSelected ? "white" : Kirigami.Theme.textColor
                                anchors.centerIn: parent

                                Behavior on color {
                                    ColorAnimation { duration: 200 }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (isLoggedIn()) {
                                        currentTab = 2
                                    } else {
                                        currentTab = index
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.margins: 20
                Layout.topMargin: 10

                Flickable {
                    anchors.fill: parent
                    contentHeight: loginContent.visible ? loginContent.implicitHeight : (registerContent.visible ? registerContent.implicitHeight : logoutContent.implicitHeight)
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: loginContent
                        visible: currentTab === 0 && !isLoggedIn()
                        width: parent.width
                        spacing: 20

                        Item { width: 1; height: 10 }

                        Text {
                            text: "Sign In"
                            font.pixelSize: 22
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        Text {
                            text: "Enter your XMPP account credentials"
                            font.pixelSize: 13
                            color: Kirigami.Theme.disabledTextColor
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        Item { width: 1; height: 5 }

                        Column {
                            width: Math.min(parent.width * 0.85, 420)
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 16

                            Column {
                                width: parent.width
                                spacing: 6

                                Text {
                                    text: "Username"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Kirigami.Theme.disabledTextColor
                                }

                                TextField {
                                    id: loginUsername
                                    width: parent.width
                                    height: 46
                                    font.pixelSize: 15
                                    placeholderText: "username@jabber.fr"
                                    placeholderTextColor: Kirigami.Theme.disabledTextColor
                                    color: Kirigami.Theme.textColor
                                    leftPadding: 14
                                    background: Rectangle {
                                        color: Kirigami.Theme.alternateBackgroundColor
                                        radius: 12
                                        border.color: loginUsername.activeFocus ? Kirigami.Theme.highlightColor : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
                                        border.width: loginUsername.activeFocus ? 2 : 1

                                        Behavior on border.color {
                                            ColorAnimation { duration: 150 }
                                        }
                                    }
                                }
                            }

                            Column {
                                width: parent.width
                                spacing: 6

                                Text {
                                    text: "Password"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Kirigami.Theme.disabledTextColor
                                }

                                TextField {
                                    id: loginPasswd
                                    width: parent.width
                                    height: 46
                                    font.pixelSize: 15
                                    echoMode: TextInput.Password
                                    placeholderText: "Enter your password"
                                    placeholderTextColor: Kirigami.Theme.disabledTextColor
                                    color: Kirigami.Theme.textColor
                                    leftPadding: 14
                                    background: Rectangle {
                                        color: Kirigami.Theme.alternateBackgroundColor
                                        radius: 12
                                        border.color: loginPasswd.activeFocus ? Kirigami.Theme.highlightColor : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
                                        border.width: loginPasswd.activeFocus ? 2 : 1

                                        Behavior on border.color {
                                            ColorAnimation { duration: 150 }
                                        }
                                    }
                                }
                            }

                            Item { width: 1; height: 4 }

                            Rectangle {
                                width: parent.width
                                height: 48
                                radius: 14
                                color: complianceChecking ? Qt.darker("#fbc02d", 1.2) : signInArea.containsMouse ? Qt.lighter("#fbc02d", 1.1) : "#fbc02d"
                                opacity: complianceChecking ? 0.7 : 1.0

                                Behavior on color {
                                    ColorAnimation { duration: 150 }
                                }

                                Text {
                                    text: complianceChecking ? "Checking compliance..." : "Sign In"
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#3E2723"
                                    anchors.centerIn: parent
                                }

                                MouseArea {
                                    id: signInArea
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    hoverEnabled: true
                                    enabled: !complianceChecking
                                    onClicked: {
                                        if (loginUsername.text === "" || loginPasswd.text === "") return
                                        complianceResults = []
                                        complianceAllPassed = false
                                        complianceChecking = true
                                        notificationPanel.visible = true
                                        xmpp.checkCompliance(loginUsername.text, loginPasswd.text)
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        id: registerContent
                        visible: currentTab === 1 && !isLoggedIn()
                        width: parent.width
                        spacing: 20

                        Item { width: 1; height: 10 }

                        Text {
                            text: "Create Account"
                            font.pixelSize: 22
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        Text {
                            text: "Register a new XMPP account"
                            font.pixelSize: 13
                            color: Kirigami.Theme.disabledTextColor
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        Item { width: 1; height: 5 }

                        Column {
                            width: Math.min(parent.width * 0.85, 420)
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 16

                            Column {
                                width: parent.width
                                spacing: 6

                                Text {
                                    text: "Server"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Kirigami.Theme.disabledTextColor
                                }

                                ComboBox {
                                    id: serverCombo
                                    width: parent.width
                                    height: 46
                                    model: ["jabber.fr", "yax.im", "xmpp.earth"]
                                    font.pixelSize: 15
                                    background: Rectangle {
                                        color: Kirigami.Theme.alternateBackgroundColor
                                        radius: 12
                                        border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
                                        border.width: 1
                                    }
                                    contentItem: Text {
                                        text: serverCombo.displayText
                                        font.pixelSize: 15
                                        color: Kirigami.Theme.textColor
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 14
                                    }
                                }
                            }

                            Column {
                                width: parent.width
                                spacing: 6

                                Text {
                                    text: "Username"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Kirigami.Theme.disabledTextColor
                                }

                                TextField {
                                    id: regUsername
                                    width: parent.width
                                    height: 46
                                    font.pixelSize: 15
                                    placeholderText: "Choose a username"
                                    placeholderTextColor: Kirigami.Theme.disabledTextColor
                                    color: Kirigami.Theme.textColor
                                    leftPadding: 14
                                    background: Rectangle {
                                        color: Kirigami.Theme.alternateBackgroundColor
                                        radius: 12
                                        border.color: regUsername.activeFocus ? Kirigami.Theme.highlightColor : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
                                        border.width: regUsername.activeFocus ? 2 : 1

                                        Behavior on border.color {
                                            ColorAnimation { duration: 150 }
                                        }
                                    }
                                }
                            }

                            Column {
                                width: parent.width
                                spacing: 6

                                Text {
                                    text: "Password"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Kirigami.Theme.disabledTextColor
                                }

                                TextField {
                                    id: regPasswd
                                    width: parent.width
                                    height: 46
                                    font.pixelSize: 15
                                    echoMode: TextInput.Password
                                    placeholderText: "Choose a password"
                                    placeholderTextColor: Kirigami.Theme.disabledTextColor
                                    color: Kirigami.Theme.textColor
                                    leftPadding: 14
                                    background: Rectangle {
                                        color: Kirigami.Theme.alternateBackgroundColor
                                        radius: 12
                                        border.color: regPasswd.activeFocus ? Kirigami.Theme.highlightColor : Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.3)
                                        border.width: regPasswd.activeFocus ? 2 : 1

                                        Behavior on border.color {
                                            ColorAnimation { duration: 150 }
                                        }
                                    }
                                }
                            }

                            Text {
                                id: regStatusText
                                text: ""
                                font.pixelSize: 13
                                color: Kirigami.Theme.positiveTextColor
                                anchors.horizontalCenter: parent.horizontalCenter
                                visible: text !== ""
                                wrapMode: Text.WordWrap
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Rectangle {
                                width: parent.width
                                height: 48
                                radius: 14
                                color: registerArea.containsMouse ? Qt.lighter("#fbc02d", 1.1) : "#fbc02d"

                                Behavior on color {
                                    ColorAnimation { duration: 150 }
                                }

                                Text {
                                    text: "Create Account"
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#3E2723"
                                    anchors.centerIn: parent
                                }

                                MouseArea {
                                    id: registerArea
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    hoverEnabled: true
                                    onClicked: {
                                        if (regUsername.text === "" || regPasswd.text === "") {
                                            regStatusText.text = "Please fill in all fields"
                                            regStatusText.color = "#EF5350"
                                            return
                                        }
                                        regStatusText.text = "Registering..."
                                        regStatusText.color = Kirigami.Theme.textColor
                                        xmpp.registerAccount(serverCombo.currentText, regUsername.text, regPasswd.text)
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        id: logoutContent
                        visible: currentTab === 2 || isLoggedIn()
                        width: parent.width
                        spacing: 24

                        Item { width: 1; height: 20 }

                        Rectangle {
                            visible: isLoggedIn()
                            width: Math.min(parent.width * 0.85, 420)
                            height: 120
                            anchors.horizontalCenter: parent.horizontalCenter
                            radius: 16
                            color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.12)
                            border.color: Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.3)
                            border.width: 1

                            Row {
                                anchors.centerIn: parent
                                spacing: 18

                                Rectangle {
                                    width: 64
                                    height: 64
                                    radius: 32
                                    color: Kirigami.Theme.highlightColor
                                    anchors.verticalCenter: parent.verticalCenter

                                    Text {
                                        text: getInitials()
                                        font.pixelSize: 22
                                        font.bold: true
                                        color: "white"
                                        anchors.centerIn: parent
                                        visible: !xmpp.avatarUrl || xmpp.avatarUrl === ""
                                    }

                                    Image {
                                        anchors.fill: parent
                                        source: xmpp.avatarUrl ? xmpp.avatarUrl : ""
                                        visible: xmpp.avatarUrl && xmpp.avatarUrl !== ""
                                        fillMode: Image.PreserveAspectCrop
                                        cache: false
                                        layer.enabled: true
                                    }
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    Text {
                                        text: getUsername()
                                        font.pixelSize: 20
                                        font.bold: true
                                        color: Kirigami.Theme.textColor
                                    }

                                    Text {
                                        text: getCleanJid()
                                        font.pixelSize: 13
                                        color: Kirigami.Theme.disabledTextColor
                                    }

                                    Row {
                                        spacing: 5
                                        Rectangle {
                                            width: 8
                                            height: 8
                                            radius: 4
                                            color: "#4CAF50"
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Text {
                                            text: "Online"
                                            font.pixelSize: 11
                                            color: "#4CAF50"
                                        }
                                    }
                                }
                            }
                        }

                        Column {
                            visible: !isLoggedIn()
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 12

                            Rectangle {
                                width: 72
                                height: 72
                                radius: 36
                                color: Kirigami.Theme.disabledTextColor
                                anchors.horizontalCenter: parent.horizontalCenter
                                opacity: 0.5

                                Text {
                                    text: "?"
                                    font.pixelSize: 28
                                    font.bold: true
                                    color: "white"
                                    anchors.centerIn: parent
                                }
                            }

                            Text {
                                text: "You are not logged in"
                                font.pixelSize: 18
                                color: Kirigami.Theme.disabledTextColor
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            Text {
                                text: "Sign in from the Login tab to get started"
                                font.pixelSize: 13
                                color: Kirigami.Theme.disabledTextColor
                                anchors.horizontalCenter: parent.horizontalCenter
                                opacity: 0.7
                            }
                        }

                        Item { width: 1; height: 8 }

                        Rectangle {
                            visible: isLoggedIn()
                            width: Math.min(parent.width * 0.85, 420)
                            height: 48
                            anchors.horizontalCenter: parent.horizontalCenter
                            radius: 14
                            color: logoutArea.containsMouse ? "#D32F2F" : "#c62828"

                            Behavior on color {
                                ColorAnimation { duration: 150 }
                            }

                            Text {
                                text: "Sign Out"
                                font.pixelSize: 16
                                font.bold: true
                                color: "white"
                                anchors.centerIn: parent
                            }

                            MouseArea {
                                id: logoutArea
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                hoverEnabled: true
                                onClicked: {
                                    xmpp.logout()
                                }
                            }
                        }
                    }
                }
            }
        }

        Column {
            id: notificationPanel
            visible: false
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.bottomMargin: 25
            anchors.rightMargin: 25
            spacing: 10
            z: 100
            width: 380

            Rectangle {
                width: parent.width
                height: 50
                radius: 8
                color: Kirigami.Theme.highlightColor

                Text {
                    text: "XMPP Compliance Check"
                    font.pixelSize: 18
                    font.bold: true
                    color: "white"
                    anchors.centerIn: parent
                }
            }

            Repeater {
                model: complianceResults

                Rectangle {
                    width: notificationPanel.width
                    height: 60
                    radius: 8
                    color: modelData.passed ? "#2E7D32" : "#C62828"

                    Row {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        Text {
                            text: modelData.passed ? "✓" : "✕"
                            font.pixelSize: 26
                            font.bold: true
                            color: "white"
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2

                            Text {
                                text: modelData.xepId
                                font.pixelSize: 16
                                font.bold: true
                                color: "white"
                            }

                            Text {
                                text: modelData.xepName
                                font.pixelSize: 14
                                color: "#FFFFFFCC"
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 65
                radius: 8
                visible: !complianceChecking && complianceResults.length > 0
                color: complianceAllPassed ? "#1B5E20" : "#B71C1C"

                Column {
                    anchors.centerIn: parent
                    spacing: 4

                    Text {
                        text: complianceAllPassed ? "All checks passed!" : "Compliance check failed!"
                        font.pixelSize: 16
                        font.bold: true
                        color: "white"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }

                    Text {
                        text: complianceAllPassed ? "Logging in..." : "Use another XMPP server."
                        font.pixelSize: 14
                        color: "#FFFFFFCC"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }
            }
        }
    }

    Timer {
        id: hideNotifTimer
        interval: 8000
        onTriggered: {
            notificationPanel.visible = false
        }
    }

    Connections {
        target: xmpp
        function onCurrentJidChanged() {
            if (isLoggedIn()) {
                currentTab = 2
            } else {
                currentTab = 0
            }
        }
        function onRegistrationSucceeded() {
            regStatusText.text = "Registration successful! You can now login."
            regStatusText.color = Kirigami.Theme.positiveTextColor
        }
        function onRegistrationFailed(reason) {
            regStatusText.text = "Registration failed: " + reason
            regStatusText.color = "#EF5350"
        }
        function onLoggedOut() {
            currentTab = 0
        }
        function onComplianceCheckResult(xepId, xepName, passed) {
            var newResults = complianceResults.slice()
            newResults.push({ "xepId": xepId, "xepName": xepName, "passed": passed })
            complianceResults = newResults
        }
        function onComplianceCheckComplete(allPassed) {
            complianceChecking = false
            complianceAllPassed = allPassed
            if (allPassed) {
                xmpp.establishConnection("fromProfile", loginUsername.text, loginPasswd.text)
                hideNotifTimer.interval = 8000
                hideNotifTimer.start()
            } else {
                hideNotifTimer.interval = 12000
                hideNotifTimer.start()
            }
        }
        function onComplianceCheckError(reason) {
            complianceChecking = false
            var newResults = complianceResults.slice()
            newResults.push({ "xepId": "Error", "xepName": reason, "passed": false })
            complianceResults = newResults
            hideNotifTimer.interval = 12000
            hideNotifTimer.start()
        }
    }
}
