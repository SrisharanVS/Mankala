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
    id: gameInvitePopup
    anchors.fill: parent
    color: "#80000000"
    
    property string boardName: ""

    SettingsManager {
        id: settings
    }

    MouseArea {
        id: backgroundMouseArea
        anchors.fill: parent
        onClicked: {
            gameInvitePopup.visible = false
            gameInvitePopup.parent.active = false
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
                    text: "Play through XMPP"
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
                                gameInvitePopup.visible = false
                                gameInvitePopup.parent.active = false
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
                    text: "Enter your Opponent's XMPP Credentials"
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

                    RowLayout {
                        spacing: 25
                        anchors.horizontalCenter: parent.horizontalCenter

                        Text {
                            text: "OPPONENT USERNAME: "
                            font.pixelSize: 22
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            Layout.preferredWidth: 250
                        }

                        TextField {
                            id: username
                            Layout.preferredWidth: 250
                            font.pixelSize: 18
                            placeholderText: qsTr("opponent@jabber.org")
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
                            text: "PLAY AS: "
                            font.pixelSize: 22
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            Layout.preferredWidth: 250
                        }

                        ComboBox {
                            id: playerSelector
                            Layout.preferredWidth: 250
                            model: ["Player 1", "Player 2"]
                            currentIndex: 0
                            font.pixelSize: 18
                            leftPadding: 10
                            focusPolicy: Qt.NoFocus
                            hoverEnabled: false
                            palette.highlight: "transparent"
                            palette.highlightedText: Kirigami.Theme.textColor
                            palette.button: Kirigami.Theme.alternateBackgroundColor
                            palette.base: Kirigami.Theme.alternateBackgroundColor
                            
                            delegate: ItemDelegate {
                                width: playerSelector.width
                                contentItem: Text {
                                    text: modelData
                                    color: Kirigami.Theme.textColor
                                    font: playerSelector.font
                                    elide: Text.ElideRight
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: playerSelector.highlightedIndex === index ? Kirigami.Theme.highlightColor : "transparent"
                                }
                                highlighted: playerSelector.highlightedIndex === index
                            }

                            contentItem: Text {
                                text: playerSelector.displayText
                                font: playerSelector.font
                                color: Kirigami.Theme.textColor
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }

                            background: Rectangle {
                                implicitWidth: 120
                                implicitHeight: 40
                                color: Kirigami.Theme.alternateBackgroundColor
                                border.color: Kirigami.Theme.textColor
                                border.width: 1
                                radius: 5
                            }

                            indicator: Text {
                                x: playerSelector.width - width - 10
                                y: (playerSelector.height - height) / 2
                                text: "▼"
                                font.pixelSize: 12
                                color: Kirigami.Theme.textColor
                            }

                            popup: Popup {
                                y: playerSelector.height
                                width: playerSelector.width
                                implicitHeight: contentItem.implicitHeight
                                padding: 1

                                contentItem: ListView {
                                    clip: true
                                    implicitHeight: contentHeight
                                    model: playerSelector.popup.visible ? playerSelector.delegateModel : null
                                    currentIndex: playerSelector.highlightedIndex
                                    interactive: false
                                }

                                background: Rectangle {
                                    color: Kirigami.Theme.alternateBackgroundColor
                                    border.color: Kirigami.Theme.textColor
                                    border.width: 1
                                    radius: 5
                                }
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
                                text: "Submit"
                                font.pixelSize: 22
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
                                console.log("Inviting: ", username.text, " as ", playerSelector.currentText, " for ", boardName);
                                xmpp.sendGameInvite(username.text, playerSelector.currentText, boardName);
                            }
                        }
                    }
                }
            }
        }
    }
} 
