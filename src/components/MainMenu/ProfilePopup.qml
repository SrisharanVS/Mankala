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
    id: profilePopup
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
                    text: {
                        let username = settings.username
                        let atIndex = username.indexOf("/")
                        return username !== "" ? "Logged in as: " + (atIndex > -1 ? username.slice(0, atIndex) : username) : ""
                    }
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
                                profilePopup.visible = false
                                profilePopup.parent.active = false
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
                    text: "Enter your XMPP Credentials to SignIn or Change Account"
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
                    spacing: 50
                    anchors.centerIn: parent

                    RowLayout {
                        spacing: 25
                        anchors.horizontalCenter: parent.horizontalCenter

                        Text {
                            text: "XMPP USERNAME: "
                            font.pixelSize: 22
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            Layout.preferredWidth: 180
                        }

                        TextField {
                            id: username
                            Layout.preferredWidth: 250
                            font.pixelSize: 18
                            placeholderText: qsTr("username@jabber.org")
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
                            text: "XMPP PASSWORD: "
                            font.pixelSize: 22
                            font.bold: true
                            color: Kirigami.Theme.textColor
                            Layout.preferredWidth: 180
                        }

                        TextField {
                            id: passwd
                            Layout.preferredWidth: 250
                            font.pixelSize: 18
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
                                console.log("USERNAME: ", username.text);
                                console.log("PASSWORD: ", passwd.text);
                                xmpp.establishConnection("fromProfile", username.text, passwd.text);
                            }
                        }
                    }
                }
            }
        }
    }
} 
