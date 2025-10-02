/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts
import Settings 1.0
// import XMPP

Rectangle {
    id: gameInvitePopup
    anchors.fill: parent
    color: "#80000000"
    signal accepted()

    SettingsManager {
        id: settings
    }

    // XMPP {
    //     id: xmppInv
    //     onGameInviteAccepted:(party, player) => {
    //         console.log("HERE")
    //         accepted(player)
    //     }
    // }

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
        height: parent.height * 0.8
        anchors.centerIn: parent
        color: "#eab676"
        radius: 20
        border.color: "#a1561a"
        border.width: 3

        MouseArea {
            anchors.fill: parent
            onClicked: {
                // Do nothing
            }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20

            Rectangle {
                id: header
                width: parent.width
                height: parent.height * 0.1
                color: "transparent"

                Text {
                    text: "Play through XMPP"
                    font.pixelSize: 24
                    font.bold: true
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
                        color: "#a1561a"

                        Text {
                            text: "✕"
                            color: "white"
                            font.pixelSize: 20
                            font.bold: true
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                gameInvitePopup.visible = false
                                gameInvitePopup.parent.active = false
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors.top: header.bottom
                width: parent.width
                height: parent.height * 0.1
                color: "transparent"
                Text {
                    text: "Enter your Opponent's XMPP Credentials"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#1B5E20"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Rectangle {
                width:  parent.width
                height: parent.height * 0.9
                anchors.top: header.bottom
                color: "transparent"

                Column {
                    spacing: 10
                    anchors.centerIn: parent

                    Row {
                        spacing: 10

                        Text {
                            id: usernameLabel
                            text: "XMPP USERNAME: "
                            verticalAlignment: Text.AlignVCenter
                        }

                        TextField {
                            id: username
                            width: 200
                            placeholderText: qsTr("username@jabber.org")
                            placeholderTextColor: "grey"
                        }
                    }

                    Row {
                        spacing: 10

                        Text {
                            id: passwdLabel
                            text: "Play as: "
                            verticalAlignment: Text.AlignVCenter
                        }

                        ComboBox {
                            id: playerSelector
                            model: ["Player 1", "Player 2"]
                            currentIndex: 0
                            font.pixelSize: 16
                        }
                    }

                    Row {
                        spacing: 10

                        Text {
                            id: boardSelectionLabel
                            text: "Choose Board: "
                            verticalAlignment: Text.AlignVCenter
                        }

                        ComboBox {
                            id: boardSelector
                            model: ["Bohnenspiel", "Oware", "Pallanguli"]
                            currentIndex: 0
                            font.pixelSize: 16
                        }
                    }


                    Button {
                        text: "Submit"
                        onClicked: {
                            console.log("USERNAME: ", username.text, playerSelector.currentText);
                            xmpp.sendGameInvite(username.text, playerSelector.currentText, boardSelector.currentText);
                        }
                    }
                }
            }
        }
    }
}

