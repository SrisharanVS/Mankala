/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Settings 1.0
import org.kde.kirigami as Kirigami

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
            gameInviteReceivedPopup.visible = false
            gameInviteReceivedPopup.parent.active = false
        }
    }

    Rectangle {
        id: popupContent
        width: parent.width * 0.9
        height: parent.height * 0.8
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
            spacing: 20

            Rectangle {
                id: header
                width: parent.width
                height: 60
                color: "transparent"

                Text {
                    text: "Game Invite Received"
                    font.pixelSize: 24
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
                                gameInviteReceivedPopup.visible = false
                                gameInviteReceivedPopup.parent.active = false
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 60
                color: "transparent"
                Text {
                    text: msg + " has invited you to a match of " + board
                    font.pixelSize: 22
                    font.bold: true
                    color: Kirigami.Theme.textColor
                    anchors.verticalCenter: parent.verticalCenter
                    wrapMode: Text.WordWrap
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Rectangle {
                width:  parent.width
                height: parent.height * 0.6
                color: "transparent"
                radius: 10

                Column {
                    spacing: 40
                    anchors.centerIn: parent

                    Text {
                        text: "You will play as: " + player
                        font.pixelSize: 22
                        font.bold: true
                        color: Kirigami.Theme.textColor
                        horizontalAlignment: Text.AlignHCenter
                    }

                    RowLayout {
                        spacing: 30
                        anchors.horizontalCenter: parent.horizontalCenter

                        Button {
                            implicitWidth: 150
                            implicitHeight: 50
                            contentItem: Text {
                                text: "Accept"
                                font.pixelSize: 20
                                font.bold: true
                                color: Kirigami.Theme.textColor
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: "#fbc02d" // Using same Yellow as requested ("same design")
                                radius: 10
                                border.color: "black"
                                border.width: 1
                            }
                            onClicked: {
                                var otherPlayer = (player === "Player 1") ? "Player 2" : "Player 1";
                                xmpp.sendInviteResponse("Accept Invite", msg, otherPlayer, board)
                            }
                        }

                        Button {
                            implicitWidth: 150
                            implicitHeight: 50
                            contentItem: Text {
                                text: "Reject"
                                font.pixelSize: 20
                                font.bold: true
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: "#d32f2f" // Red for reject
                                radius: 10
                                border.color: "black"
                                border.width: 1
                            }
                            onClicked: {
                                var otherPlayer = (player === "Player 1") ? "Player 2" : "Player 1";
                                xmpp.sendInviteResponse("Reject Invite", msg, otherPlayer, board)
                            }
                        }
                    }
                }
            }
        }
    }
}
