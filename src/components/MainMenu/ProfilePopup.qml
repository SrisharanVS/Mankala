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
        width: parent.width * 0.9
        height: parent.height * 0.85
        anchors.centerIn: parent
        color: Kirigami.Theme.backgroundColor
        radius: 20
        border.color: Kirigami.Theme.highlightColor
        border.width: 3
        
        MouseArea {
            anchors.fill: parent
            onClicked: {
            }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15
            
            Rectangle {
                id: header
                width: parent.width
                height: 50
                color: "transparent"
                
                Text {
                    text: {
                        let username = settings.username
                        let atIndex = username.indexOf("/")
                        return username !== "" ? "Logged in as: " + (atIndex > -1 ? username.slice(0, atIndex) : username) : "Not logged in"
                    }
                    font.pixelSize: 20
                    font.bold: true
                    color: Kirigami.Theme.textColor
                    anchors.centerIn: parent
                }

                Item {
                    width: 40
                    height: 40
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 20
                        color: Kirigami.Theme.highlightColor

                        Text {
                            text: "✕"
                            color: "white"
                            font.pixelSize: 24
                            font.bold: true
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                profilePopup.visible = false
                                profilePopup.parent.active = false
                            }
                        }
                    }
                }
            }

            Row {
                width: parent.width
                height: 45
                spacing: 0

                Repeater {
                    model: ["Login", "Register", "Logout"]
                    delegate: Rectangle {
                        width: parent.width / 3
                        height: 45
                        color: currentTab === index ? Kirigami.Theme.highlightColor : Kirigami.Theme.alternateBackgroundColor
                        radius: index === 0 ? 10 : (index === 2 ? 10 : 0)

                        Rectangle {
                            visible: index === 0
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: parent.radius
                            color: parent.color
                        }

                        Rectangle {
                            visible: index === 2
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: parent.radius
                            color: parent.color
                        }

                        Text {
                            text: modelData
                            font.pixelSize: 18
                            font.bold: true
                            color: currentTab === index ? "white" : Kirigami.Theme.textColor
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: currentTab = index
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: parent.height - header.height - 45 - 30

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    visible: currentTab === 0

                    Column {
                        spacing: 40
                        anchors.centerIn: parent

                        Text {
                            text: "Sign In to Your XMPP Account"
                            font.pixelSize: 20
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        RowLayout {
                            spacing: 25
                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                text: "USERNAME: "
                                font.pixelSize: 20
                                font.bold: true
                                color: Kirigami.Theme.textColor
                                Layout.preferredWidth: 160
                            }

                            TextField {
                                id: loginUsername
                                Layout.preferredWidth: 250
                                font.pixelSize: 16
                                placeholderText: qsTr("username@jabber.fr")
                                placeholderTextColor: "grey"
                                color: Kirigami.Theme.textColor
                                background: Rectangle {
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    radius: 5
                                    border.color: Kirigami.Theme.textColor
                                    border.width: 1
                                }
                            }
                        }

                        RowLayout {
                            spacing: 25
                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                text: "PASSWORD: "
                                font.pixelSize: 20
                                font.bold: true
                                color: Kirigami.Theme.textColor
                                Layout.preferredWidth: 160
                            }

                            TextField {
                                id: loginPasswd
                                Layout.preferredWidth: 250
                                font.pixelSize: 16
                                echoMode: TextInput.Password
                                placeholderText: qsTr("password")
                                placeholderTextColor: "grey"
                                color: Kirigami.Theme.textColor
                                background: Rectangle {
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    radius: 5
                                    border.color: Kirigami.Theme.textColor
                                    border.width: 1
                                }
                            }
                        }

                        Item {
                            width: parent.width
                            height: 50
                            anchors.horizontalCenter: parent.horizontalCenter
                            
                            Button {
                                anchors.centerIn: parent
                                contentItem: Text {
                                    text: "Sign In"
                                    font.pixelSize: 20
                                    font.bold: true
                                    color: Kirigami.Theme.textColor
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: "#fbc02d"
                                    radius: 10
                                    border.color: "black"
                                    border.width: 1
                                }
                                onClicked: {
                                    xmpp.establishConnection("fromProfile", loginUsername.text, loginPasswd.text);
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    visible: currentTab === 1

                    Column {
                        spacing: 35
                        anchors.centerIn: parent

                        Text {
                            text: "Create a New XMPP Account"
                            font.pixelSize: 20
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        RowLayout {
                            spacing: 25
                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                text: "SERVER: "
                                font.pixelSize: 20
                                font.bold: true
                                color: Kirigami.Theme.textColor
                                Layout.preferredWidth: 160
                            }

                            ComboBox {
                                id: serverCombo
                                Layout.preferredWidth: 250
                                model: ["jabber.fr", "yax.im", "xmpp.earth"]
                                font.pixelSize: 16
                                background: Rectangle {
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    radius: 5
                                    border.color: Kirigami.Theme.textColor
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: serverCombo.displayText
                                    font.pixelSize: 16
                                    color: Kirigami.Theme.textColor
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 10
                                }
                            }
                        }

                        RowLayout {
                            spacing: 25
                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                text: "USERNAME: "
                                font.pixelSize: 20
                                font.bold: true
                                color: Kirigami.Theme.textColor
                                Layout.preferredWidth: 160
                            }

                            TextField {
                                id: regUsername
                                Layout.preferredWidth: 250
                                font.pixelSize: 16
                                placeholderText: qsTr("desired username")
                                placeholderTextColor: "grey"
                                color: Kirigami.Theme.textColor
                                background: Rectangle {
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    radius: 5
                                    border.color: Kirigami.Theme.textColor
                                    border.width: 1
                                }
                            }
                        }

                        RowLayout {
                            spacing: 25
                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                text: "PASSWORD: "
                                font.pixelSize: 20
                                font.bold: true
                                color: Kirigami.Theme.textColor
                                Layout.preferredWidth: 160
                            }

                            TextField {
                                id: regPasswd
                                Layout.preferredWidth: 250
                                font.pixelSize: 16
                                echoMode: TextInput.Password
                                placeholderText: qsTr("password")
                                placeholderTextColor: "grey"
                                color: Kirigami.Theme.textColor
                                background: Rectangle {
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    radius: 5
                                    border.color: Kirigami.Theme.textColor
                                    border.width: 1
                                }
                            }
                        }

                        Text {
                            id: regStatusText
                            text: ""
                            font.pixelSize: 14
                            color: Kirigami.Theme.positiveTextColor
                            anchors.horizontalCenter: parent.horizontalCenter
                            visible: text !== ""
                        }

                        Item {
                            width: parent.width
                            height: 50
                            anchors.horizontalCenter: parent.horizontalCenter
                            
                            Button {
                                anchors.centerIn: parent
                                contentItem: Text {
                                    text: "Register"
                                    font.pixelSize: 20
                                    font.bold: true
                                    color: Kirigami.Theme.textColor
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: "#fbc02d"
                                    radius: 10
                                    border.color: "black"
                                    border.width: 1
                                }
                                onClicked: {
                                    if (regUsername.text === "" || regPasswd.text === "") {
                                        regStatusText.text = "Please fill in all fields"
                                        regStatusText.color = "red"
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

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    visible: currentTab === 2

                    Column {
                        spacing: 40
                        anchors.centerIn: parent

                        Text {
                            text: {
                                let username = settings.username
                                let atIndex = username.indexOf("/")
                                if (username !== "") {
                                    return "Currently logged in as:\n" + (atIndex > -1 ? username.slice(0, atIndex) : username)
                                }
                                return "You are not currently logged in."
                            }
                            font.pixelSize: 20
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            horizontalAlignment: Text.AlignHCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                        }

                        Item {
                            width: parent.width
                            height: 50
                            anchors.horizontalCenter: parent.horizontalCenter
                            visible: settings.username !== ""
                            
                            Button {
                                anchors.centerIn: parent
                                contentItem: Text {
                                    text: "Logout"
                                    font.pixelSize: 20
                                    font.bold: true
                                    color: "white"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: "#c62828"
                                    radius: 10
                                    border.color: "#b71c1c"
                                    border.width: 1
                                }
                                onClicked: {
                                    xmpp.logout()
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: xmpp
        function onRegistrationSucceeded() {
            regStatusText.text = "Registration successful! You can now login."
            regStatusText.color = Kirigami.Theme.positiveTextColor
        }
        function onRegistrationFailed(reason) {
            regStatusText.text = "Registration failed: " + reason
            regStatusText.color = "red"
        }
        function onLoggedOut() {
            currentTab = 0
        }
    }
} 
