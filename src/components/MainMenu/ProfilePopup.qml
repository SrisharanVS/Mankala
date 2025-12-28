/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts
import Settings 1.0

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
                    text: {
                        var jid = xmpp.currentJid
                        if(!jid || jid == "Not Logged In"){
                            return "Not Logged In"
                        }    
                        var atIndex = jid.indexOf("/")
                        var cleanName = (atIndex > -1) ? jid.slice(0, atIndex) : jid
                        return "Logged in as: " + cleanName
                    }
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
                                profilePopup.visible = false
                                profilePopup.parent.active = false
                            }
                        }
                    }
                }
            }
            Rectangle {
                width: parent.width
                height: parent.height * 0.1
                color: "transparent"
                Text {
                    text: "Enter your XMPP Credentials to SignIn or Change Account"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#1B5E20"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Rectangle {
                width:  parent.width
                height: parent.height * 0.9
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
                            spacing: 10
                            anchors.centerIn: parent

                            Text {
                                id: usernameLabel
                                text: "XMPP USERNAME: "
                                width: implicitWidth
                                verticalAlignment: Text.AlignVCenter
                            }

                            TextField {
                                id: username
                                width: header.width * 0.25
                                placeholderText: qsTr("username@jabber.org")
                                placeholderTextColor: "grey"
                            }
                        }
                    }

                    Rectangle {
                        width: passwd.implicitWidth
                        height: passwd.implicitHeight
                        color: "transparent"

                        Row {
                            spacing: 10
                            anchors.centerIn: parent

                            Text {
                                id: passwdLabel
                                text: "XMPP PASSWORD: "

                                width: implicitWidth
                                verticalAlignment: Text.AlignVCenter
                            }

                            TextField {
                                id: passwd
                                width: header.width * 0.25
                                echoMode: TextInput.Password
                                placeholderText: qsTr("password")
                                placeholderTextColor: "grey"
                                Layout.fillWidth: true
                            }
                        }
                    }

                    Button {
                        text: "Submit"
                        onClicked: {
                            console.log("USERNAME: ", username.text);
                            console.log("PASSWORD: ", passwd.text);
                            // settings.saveCredentials(username.text, passwd.text);
                            xmpp.establishConnection("fromProfile", username.text, passwd.text);
                        }
                    }
                }
            }
        }
    }
} 
