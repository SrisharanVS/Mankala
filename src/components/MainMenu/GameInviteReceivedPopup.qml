/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts
import Settings 1.0

Rectangle {
    property string msg: ""
    property string gameId: ""
    property string player: ""
    property string board: ""
    id: gameInviteReceivedPopup
    anchors.fill: parent
    color: "#80000000"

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
                    text: msg + " has invited you to a match of " + board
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
                                gameInviteReceivedPopup.visible = false
                                gameInviteReceivedPopup.parent.active = false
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
                    text: "You are " + player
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

                    Rectangle {
                        width: username.implicitWidth
                        height: username.implicitHeight
                        color: "transparent"
                        // anchors.centerIn: parent

                        Row {
                            id:username
                            spacing: 10
                            anchors.centerIn: parent

                            Button {
                                id: acceptButton
                                height: 50
                                width: 200
                                anchors.centerIn: parent.parent
                                text: "Accept Invite"
                                onClicked: {
                                    var otherPlayer = (player === "Player 1") ? "Player 2" : "Player 1";
                                    xmpp.sendInviteResponse("Accept Invite", msg, otherPlayer, board, gameId)
                                }
                            }

                            Button {
                                id: rejectButton
                                height: 50
                                width: 200
                                anchors.centerIn: parent.parent
                                text: "Reject Invite"
                                onClicked: {
                                    var otherPlayer = (player === "Player 1") ? "Player 2" : "Player 1";
                                    xmpp.sendInviteResponse("Reject Invite", msg, otherPlayer, board, gameId)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}


