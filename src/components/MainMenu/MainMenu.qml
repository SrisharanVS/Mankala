/*
    SPDX-FileCopyrightText: 2025 Srisharan V S <srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import GameWindow

// import XMPP 1.0

Rectangle {
    property int screenWidth: 0
    property int screenHeight: 0
    property string boardName: "Bohnenspiel"

    id: homepage
    width: screenWidth
    height: screenHeight
    anchors.fill: parent

    // Kirigami Theme Configuration
    readonly property bool isDark: Qt.styleHints.colorScheme === Qt.ColorScheme.Dark

    Kirigami.Theme.inherit: false
    
    Kirigami.Theme.backgroundColor: isDark ? "#2D1E1B" : "#E6D5B8"
    Kirigami.Theme.highlightColor: isDark ? "#D4AF37" : "#A05A40"
    Kirigami.Theme.textColor: isDark ? "#E6D5B8" : "#4E342E"
    Kirigami.Theme.positiveTextColor: isDark ? "#D4AF37" : "#BA775D"
    Kirigami.Theme.disabledTextColor: isDark ? "#8D6E63" : "#6D4C41"
    Kirigami.Theme.alternateBackgroundColor: isDark ? "#4E342E" : "#FFF176"

    color: Kirigami.Theme.backgroundColor

    SettingsManager {
        id: settings
    }

    // XMPP {
    //     id:xmpp
    //     Component.onCompleted: {
    //         xmpp.establishConnection("fromProfile", settings.getUsername(), settings.getPassword())
    //     }

    //     onLoginSucceeded: (location) => {
    //         if(location === "fromProfile")
    //         {
    //             successPopup.open()
    //         }
    //     }
    //     onLoginFailed: (reason) => {
    //         failPopup.text = "Login failed: " + reason
    //         failPopup.open()
    //     }
    //     onGameInviteSent: () => {
    //         inviteSuccessPopup.open()
    //     }
    //     onGameInviteReceived: (msg, gameId, player, board) => {
    //                               gameInviteReceivedLoader.active = true
    //                               console.log("Inside Onclick handler")
    //                               gameInviteReceivedLoader.setSource("GameInviteReceivedPopup.qml", { msg: msg, gameId: gameId, player: player, board: board })
    //                           }
    //     onGameInviteAccepted: (party, player, board) => {
    //                               if(screenHeight > screenWidth) {
    //                                   window.stack.push("../GameWindow/GameWindowLandscape.qml", {
    //                                       boardName: board,
    //                                       screenWidth: screenWidth,
    //                                       screenHeight: screenHeight,
    //                                       opponent: "xmpp",
    //                                       player: player,
    //                                       xmppClass: xmpp
    //                                   })
    //                               } else {
    //                                   window.stack.push("../GameWindow/GameWindowPortrait.qml", {
    //                                       boardName: board,
    //                                       screenWidth: screenWidth,
    //                                       screenHeight: screenHeight,
    //                                       opponent: "xmpp",
    //                                       player: player,
    //                                       xmppClass: xmpp
    //                                   })
    //                               }
    //                           }
    // }

    Component.onCompleted: {
        console.log("Main Menu Loaded. Checking for saved credentials...");
        xmpp.attemptAutoLogin();
    }

    Connections {
        target: xmpp
        onLoginSucceeded: function(location) {
            if (location === "fromProfile") {
                successPopup.open()
                profileLoader.active = false
            } else if (location == "AutoLogin") {
                console.log("UI: Auto-login successful! Updating interface...")
            }
        }
        onLoginFailed: function(reason) {
            failPopup.text = "Login failed: " + reason
            failPopup.open()
        }
        onGameInviteSent: function() {
            inviteSuccessPopup.open()
        }
        onGameInviteReceived: function(msg, gameId, player, board) {
            gameInviteReceivedLoader.active = true
            if (gameInviteReceivedLoader.item) {
                gameInviteReceivedLoader.item.msg = msg
                gameInviteReceivedLoader.item.gameId = gameId
                gameInviteReceivedLoader.item.player = player
                gameInviteReceivedLoader.item.board = board
            }
        }
        onGameInviteAccepted: function(party, player, board) {
            gameInviteLoader.active = false
            gameInviteReceivedLoader.active = false
            if (screenHeight > screenWidth) {
                window.stack.push("../GameWindow/GameWindowLandscape.qml", {
                    boardName: board,
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                    opponent: "xmpp",
                    player: player,
                    xmppClass: xmpp
                })
            } else {
                window.stack.push("../GameWindow/GameWindowPortrait.qml", {
                    boardName: board,
                    screenWidth: screenWidth,
                    screenHeight: screenHeight,
                    opponent: "xmpp",
                    player: player,
                    xmppClass: xmpp
                })
            }
        }
    }

    function navigateToGame(board, player, opponentType) {
        var page = (screenHeight > screenWidth) ? "../GameWindow/GameWindowLandscape.qml" : "../GameWindow/GameWindowPortrait.qml"
        
        window.stack.push(page, {
            boardName: board,
            screenWidth: screenWidth,
            screenHeight: screenHeight,
            opponent: opponentType,
            player: player,
            xmppClass: xmpp
        })
    }

    Popup {
        id: inviteSuccessPopup
        modal: true
        focus: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        contentItem: Label { text: "Player Invited!"; padding: 10 }
    }
    Popup {
        id: successPopup
        modal: true
        focus: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        contentItem: Label { text: "Login successful!"; padding: 10 }
    }
    Popup {
        id: failPopup
        property alias text: failLabel.text
        modal: true
        focus: true
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        contentItem: Label { id: failLabel; text: "Login failed"; padding: 10 }
    }
    Loader {
        id: rulesLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: RulesPopup { boardName: boardName }
    }
    Loader {
        id: gameInviteLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: GameInvitePopup { boardName: boardName }
    }
    Loader {
        id: gameInviteReceivedLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: GameInviteReceivedPopup {}
    }
    Loader {
        id: profileLoader
        anchors.fill: parent
        active: false
        z: 1000
        sourceComponent: ProfilePopup {}
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 40
        spacing: 20

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 50

            Rectangle {
                width: 100
                height: 40
                color: Kirigami.Theme.highlightColor
                radius: 20
                Layout.alignment: Qt.AlignVCenter

                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    Image {
                        source: "qrc:/images/help-contents.svg" 
                        width: 20; height: 20
                        sourceSize: Qt.size(20, 20)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: "Rules"
                        color: "white"
                        font.pixelSize: 14
                        font.bold: true
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        rulesLoader.active = true
                        rulesLoader.item.visible = true
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "MANKALA NEXT GEN"
                font.family: "Minecraft"
                font.pixelSize: 24
                font.bold: true
                color: Kirigami.Theme.textColor
                Layout.alignment: Qt.AlignCenter
            }

            Item { Layout.fillWidth: true }

            Rectangle {
                width: 100
                height: 40
                color: Kirigami.Theme.highlightColor
                radius: 20
                Layout.alignment: Qt.AlignVCenter

                Row {
                    anchors.centerIn: parent
                    spacing: 8
                     Image {
                        source: "qrc:/images/user-identity.svg"
                        width: 20; height: 20
                        sourceSize: Qt.size(20, 20)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: "Profile"
                        color: "white"
                        font.pixelSize: 14
                        font.bold: true
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        profileLoader.active = true
                        profileLoader.item.visible = true
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 20 }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: 20

            Text {
                text: "Select Game"
                font.pixelSize: 28
                font.bold: true
                color: Kirigami.Theme.textColor
                Layout.alignment: Qt.AlignHCenter
            }

            Rectangle {
                Layout.preferredWidth: 300
                Layout.preferredHeight: 300
                Layout.alignment: Qt.AlignHCenter
                color: "transparent"

                Rectangle {
                    anchors.centerIn: parent
                    width: 240
                    height: 240
                    color: "#fff176"
                    radius: 20
                    border.color: Kirigami.Theme.highlightColor
                    border.width: 4
                    
                    Text {
                        anchors.centerIn: parent
                        text: boardName
                        color: "black"
                        font.pixelSize: 24
                        font.bold: true
                        font.family: "Minecraft"
                    }
                    
                    Text {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 20
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Click to Change"
                        color: "black"
                        font.bold: true
                        font.pixelSize: 14
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: arenaPopup.open()
                }
            }
            
            Popup {
                id: arenaPopup
                parent: Overlay.overlay
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                modal: true
                focus: true
                closePolicy: Popup.CloseOnPressOutside | Popup.CloseOnEscape
                
                onOpened: {
                    for(var i=0; i<boardModel.count; i++) {
                        if(boardModel.get(i).name === boardName) {
                            arenaList.currentIndex = i;
                            break;
                        }
                    }
                }
                
                background: Rectangle { color: "transparent" }

                Overlay.modal: Rectangle {
                    color: "#E6000000" 
                }

                contentItem: Item {
                    anchors.fill: parent
                    
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: parent.height
                        color: "transparent"
               
                        ListModel {
                            id: boardModel
                            ListElement { name: "Bohnenspiel" }
                            ListElement { name: "Oware" }
                            ListElement { name: "Pallanguli" }
                        }

                        Component {
                            id: arenaDelegate
                            Item {
                                width: ListView.view.width
                                height: 340 
                                
                                property bool isCurrent: ListView.isCurrentItem

                                Text {
                                    anchors.bottom: selectionBox.top
                                    anchors.bottomMargin: 20
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: name
                                    color: "white"
                                    font.pixelSize: isCurrent ? 36 : 24
                                    font.bold: true
                                    font.family: "Minecraft"
                                    opacity: isCurrent ? 1.0 : 0.5
                                    Behavior on font.pixelSize { NumberAnimation { duration: 250 } }
                                    Behavior on opacity { NumberAnimation { duration: 250 } }
                                    z: 2
                                }

                                Rectangle {
                                    id: selectionBox
                                    anchors.centerIn: parent
                                    width: 250
                                    height: 250
                                    color: (name === "Bohnenspiel") ? Kirigami.Theme.backgroundColor : (isCurrent ? "#28170e" : "#1a0f09")
                                    radius: 20
                                    scale: isCurrent ? 1.1 : 0.85
                                    Behavior on scale { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }
                                    border.width: 0
                                    border.color: "transparent"

                                    Item {
                                        anchors.fill: parent
                                        visible: name === "Bohnenspiel"
                                        scale: 1.15

                                        Rectangle {
                                            id: boardBase
                                            anchors.centerIn: parent
                                            width: parent.width * 0.98
                                            height: parent.height * 0.50
                                            
                                            radius: 20 
                                            clip: true
                                            color: "#8B5A2B"
                                            rotation: -18

                                            Canvas {
                                                id: noiseCanvas
                                                anchors.fill: parent
                                                
                                                onPaint: {
                                                    var ctx = getContext("2d");
                                                    ctx.beginPath();
                                                    ctx.roundedRect(0, 0, width, height, 20, 20);
                                                    ctx.clip();
                                                    
                                                    var cols = Math.floor(width / 2);
                                                    var rows = Math.floor(height / 2);
                                                    var cellW = width / cols;
                                                    var cellH = height / rows;
                                                    
                                                    function hash(x, y) {
                                                        var p = x * 12.9898 + y * 78.233;
                                                        return (Math.sin(p) * 43758.5453) % 1;
                                                    }
                                                    
                                                    function noise(x, y) {
                                                        var i = Math.floor(x);
                                                        var j = Math.floor(y);
                                                        var f_x = x - i;
                                                        var f_y = y - j;
                                                        
                                                        var u = f_x * f_x * (3.0 - 2.0 * f_x);
                                                        var v = f_y * f_y * (3.0 - 2.0 * f_y);
                                                        
                                                        var a = hash(i, j);
                                                        var b = hash(i + 1, j);
                                                        var c = hash(i, j + 1);
                                                        var d = hash(i + 1, j + 1);
                                                        
                                                        return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v;
                                                    }
                                                    
                                                    function fbm(x, y) {
                                                        var v = 0.0;
                                                        var a = 0.5;
                                                        var shift = 100.0;
                                                        var nx = x;
                                                        var ny = y;
                                                        for (var i = 0; i < 4; ++i) {
                                                            v += a * noise(nx, ny);
                                                            nx = nx * 2.0 + shift;
                                                            ny = ny * 2.0 + shift;
                                                            a *= 0.5;
                                                        }
                                                        return v;
                                                    }

                                                    for (var y = 0; y < rows; y++) {
                                                        for (var x = 0; x < cols; x++) {
                                                            var n = fbm(x * 0.02, y * 0.1); 
                                                            var wood = n * 15.0;
                                                            wood = wood - Math.floor(wood);
                                                            
                                                            var r = Math.floor(139 + wood * 40 - 20); 
                                                            var g = Math.floor(69 + wood * 30 - 15);
                                                            var b = Math.floor(19 + wood * 20 - 10);

                                                            ctx.fillStyle = "rgb(" + r + "," + g + "," + b + ")";
                                                            ctx.fillRect(x * cellW, y * cellH, cellW, cellH);
                                                        }
                                                    }
                                                }
                                            }

                                            Rectangle {
                                                anchors.fill: parent
                                                radius: parent.radius
                                                color: "transparent"
                                                border.color: "#3e2723"
                                                border.width: 3
                                            }

                                            Rectangle {
                                                id: leftStore
                                                width: parent.width * 0.13
                                                height: parent.height * 0.75
                                                anchors.left: parent.left
                                                anchors.verticalCenter: parent.verticalCenter
                                                anchors.leftMargin: 12
                                                radius: width / 2
                                                color: "#2a1508"
                                                border.color: "#1a0f09"
                                                border.width: 2
                                            }

                                            Rectangle {
                                                id: rightStore
                                                width: parent.width * 0.13
                                                height: parent.height * 0.75
                                                anchors.right: parent.right
                                                anchors.verticalCenter: parent.verticalCenter
                                                anchors.rightMargin: 12
                                                radius: width / 2
                                                color: "#2a1508"
                                                border.color: "#1a0f09"
                                                border.width: 2
                                            }

                                            Grid {
                                                id: pitsGrid
                                                anchors.centerIn: parent
                                                rows: 2
                                                columns: 6
                                                spacing: 9
                                                
                                                Repeater {
                                                    model: 12
                                                    delegate: Item {
                                                        width: (boardBase.width - leftStore.width - rightStore.width - 40 - 45) / 6
                                                        height: width
                                                        
                                                        Text {
                                                            anchors.horizontalCenter: parent.horizontalCenter
                                                            anchors.top: index < 6 ? undefined : parent.bottom
                                                            anchors.bottom: index < 6 ? parent.top : undefined
                                                            text: "6"
                                                            color: "white"
                                                            font.pixelSize: 11
                                                            font.bold: true
                                                            opacity: 0.95
                                                        }

                                                        Rectangle {
                                                            anchors.centerIn: parent
                                                            width: parent.width * 1.05
                                                            height: parent.width * 1.05
                                                            radius: width / 2
                                                            color: "#2a1508"
                                                            border.color: "#1a0f09"
                                                            border.width: 2
                                                            
                                                            Repeater {
                                                                model: 3 + Math.floor(Math.random() * 3)
                                                                delegate: Rectangle {
                                                                    width: 5.5
                                                                    height: 5.5
                                                                    radius: width / 2
                                                                    color: "white"
                                                                    border.color: "#aaa"
                                                                    border.width: 0.5
                                                                    x: 6 + Math.random() * (parent.width - 15)
                                                                    y: 6 + Math.random() * (parent.height - 15)
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        arenaList.currentIndex = index
                                        boardName = name
                                        arenaPopup.close()
                                    }
                                }
                            }
                        }

                        ListView {
                            id: arenaList
                            anchors.fill: parent
                            model: boardModel
                            delegate: arenaDelegate
                            
                            snapMode: ListView.SnapToItem
                            preferredHighlightBegin: height / 2 - 170
                            preferredHighlightEnd: height / 2 - 170
                            highlightRangeMode: ListView.StrictlyEnforceRange
                            highlightMoveDuration: 400
                            orientation: ListView.Vertical
                            clip: false
                            
                            header: Item { height: (ListView.view.height - 340) / 2; width: ListView.view.width }
                            footer: Item { height: (ListView.view.height - 340) / 2; width: ListView.view.width }
                        }
                    }
                }
            }
            
            Text {
                text: "Select a game variation and choose an opponent"
                font.pixelSize: 16
                font.bold: true
                color: Kirigami.Theme.textColor
                Layout.alignment: Qt.AlignHCenter
            }
        }

        Item { Layout.fillHeight: true }

        RowLayout {
            Layout.fillWidth: true
            Layout.maximumWidth: 800
             Layout.alignment: Qt.AlignHCenter
            spacing: 20

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 110
                color: "#fff176"
                radius: 20
                
                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 5
                    z: -1
                    color: "#fbc02d" 
                    radius: 20
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 2
                    
                    Image {
                        source: "qrc:/images/system-users.svg"
                        width: 30; height: 30
                        sourceSize: Qt.size(30, 30)
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Play against Friend"
                        font.pixelSize: 16
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Text {
                        text: "Local Multiplayer"
                        font.pixelSize: 10
                        color: Kirigami.Theme.disabledTextColor
                        Layout.alignment: Qt.AlignHCenter
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: navigateToGame(boardName, "Player 1", "human")
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 110
                color: "#fff176"
                 radius: 20
                 
                Rectangle {
                    anchors.fill: parent
                     anchors.topMargin: 5
                    z: -1
                    color: "#fbc02d"
                    radius: 20
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 2
                    
                     Image {
                        source: "qrc:/images/computer.svg"
                        width: 30; height: 30
                        sourceSize: Qt.size(30, 30)
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Play against AI"
                        font.pixelSize: 16
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Text {
                        text: "Single Player"
                        font.pixelSize: 10
                        color: Kirigami.Theme.disabledTextColor
                        Layout.alignment: Qt.AlignHCenter
                    }
                }

                MouseArea {
                     anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: navigateToGame(boardName, "Player 1", "ai")
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.maximumWidth: 800
             Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: 110
            color: "#fff176"
            radius: 20
            
             Rectangle {
                    anchors.fill: parent
                     anchors.topMargin: 5
                    z: -1
                    color: "#fbc02d"
                    radius: 20
                }

             RowLayout {
                anchors.centerIn: parent
                spacing: 20

                Image {
                        source: "qrc:/images/globe.svg"
                        width: 30; height: 30
                        sourceSize: Qt.size(30, 30)
                        Layout.alignment: Qt.AlignVCenter
                    }

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "Play Online"
                        font.pixelSize: 16
                        font.bold: true
                    }
                    Text {
                        text: "Matchmaking & Ranked Games"
                        font.pixelSize: 10
                        color: Kirigami.Theme.disabledTextColor
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    gameInviteLoader.active = true
                    gameInviteLoader.item.visible = true
                }
            }
        }
        
        Item { Layout.fillHeight: true }
    }
}

