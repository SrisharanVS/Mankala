/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: rulesPopup
    anchors.fill: parent
    color: "#80000000" // Semi-transparent background
    
    property string boardName: ""
    property string selectedGame: "Bohnenspiel"
    
    // Background MouseArea to close when clicking outside
    MouseArea {
        id: backgroundMouseArea
        anchors.fill: parent
        onClicked: {
            rulesPopup.visible = false
            rulesPopup.parent.active = false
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
        
        // MouseArea to prevent clicks inside from closing the popup
        MouseArea {
            anchors.fill: parent
            onClicked: {
                // Do nothing - prevent event from bubbling up to backgroundMouseArea
            }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 20
            
            Rectangle {
                id: header
                width: parent.width
                height: 50
                color: "transparent"
                
                Row {
                    anchors.fill: parent
                    
                    Text {
                        text: "Game Rules"
                        font.pixelSize: 24
                        font.bold: true
                        color: "#1B5E20"
                        anchors.verticalCenter: parent.verticalCenter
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
                                    rulesPopup.visible = false
                                    rulesPopup.parent.active = false
                                }
                            }
                        }
                    }
                }
            }

            ComboBox {
                id: boardSelector
                model: ["Bohnenspiel", "Oware", "Pallanguli"]
                currentIndex: 0 
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width * 0.6
                font.pixelSize: 16
                onActivated: {
                        boardName = currentText
                        console.log("Board: ", boardName);
                    }
            }
            
            ScrollView {
                width: parent.width
                height: parent.height - header.height - boardSelector.height - 40 // Subtract spacing
                
                TextArea {
                    id: rulesText
                    readOnly: true
                    wrapMode: TextArea.Wrap
                    textFormat: TextArea.RichText
                    font.pixelSize: 16
                    color: "#1B5E20"
                    background: Rectangle {
                        color: "transparent"
                    }
                    
                    text: {
                        if (boardName === "Bohnenspiel" || (boardName === "" && boardSelector.currentIndex === 0)) {
                            return "<h3>Bohnenspiel</h3>" +
                            "<p>Bohnenspiel is played on a board with 2 rows, each with 6 holes, and 2 end-holes, called stores. Each player owns the store to their right hand and controls the holes on their side of the board.</p>" +
                            "<p>At the beginning, all holes are filled with 6 counters. The starting player chooses one of the holes under their control and removes all counters in it. The player goes through the holes next to the chosen one anticlockwise, placing one counter in each one until they have no more counters in their hand. Both stores are skipped. This is called sowing.</p>" +
                            "<p>If the last counter falls into a hole, bringing the total number of counters in the hole to 2, 4, or 6, these counters are captured and put in the player's store. When a capture is made, the preceding hole is checked and captured according to the same rule. The captures are repeated until the previous hole has some number of counters other than 2, 4, or 6.</p>" +
                            "<p>The game ends when a player cannot move anymore; the remaining seeds on the board are given to the opposing player, and the winner is the one with more seeds.</p>"
                        } else if (boardName === "Oware" || (boardName === "" && boardSelector.currentIndex === 1)) {
                            return "<h3>Oware</h3>" +
                            "<p>Oware is played on a board with 2 rows, each with 6 holes, and 2 end-holes, called stores. Each player owns the store to their right hand and controls the holes on their side of the board.</p>" +
                            "<p>At the beginning, all holes are filled with 4 counters. The starting player chooses one of the holes under their control and removes all counters in it. The player goes through the holes next to the chosen one anticlockwise, placing one counter in each one until they have no more counters in their hand. Both stores are skipped and the starting hole is always left empty, so it will also be skipped if there were 12 or more counters inside it. This is called sowing.</p>" +
                            "<p>If the last counter falls into a hole controlled by the opponent, bringing the total number of counters in the hole to 2 or 3, these counters are captured and put in the player's store. When a capture is made, the preceding hole is checked and captured according to the same rule. The captures are repeated until the previous hole does not belong to the opponent or it has some number of counters other than 2 or 3. The only exception to this is when a Grand Slam occurs. A Grand Slam is a move that would capture all of the opponent's counters, and in this case no counters are captured, as this would prevent the opponent from continuing the game.</p>" +
                            "<p>This is related to a more general rule, that states that a player should make moves that allow the opponent to continue playing. If the opponent's holes are all empty, the player should make a move that places pebbles in the opponent's side of the board. If no such move is possible, the current player captures all seeds in their own territory, ending the game.</p>" +
                            "<p>The game ends when a player has 25 or more counters in their store.</p>"
                        } else if (boardName === "Pallanguli" || (boardName === "" && boardSelector.currentIndex === 2)) {
                            return "<h3>Pallanguli</h3>" +
                            "<p>Pallanguli is played with a rectangular board that has two rows and 7 pits on each side, along with pebbles/coins. To begin, each pit is filled with 6 coins (the number of coins varies). The first player picks up coins from one of the pits and starts to drop them in an anti-clockwise direction in each succeeding pit. If the player reaches the last pit in the row, he/she continues on their opponent's side.</p>" +
                            "<p>Once the last coin is dropped, the player takes the coin from the next pit and continues playing in the same way. If the last coin falls into a pit where the next pit is empty, the coins in the pit beyond the empty pit are captured and stored by the player. The player continues playing from the next cup containing coins. If the last coin falls into a pit with two empty holes beyond, the player's turn comes to an end.</p>" +
                            "<p>The opponent now continues to play in the same way, taking coins from any of his pits and going around dropping the coins in a counter-clockwise direction. If, after dropping a pebble into a pit, the pit contains four coins, these coins are also captured by the player. The round is over when no coins remain.</p>"
                        } else {
                            return "<p>Please select a game variant to view its rules.</p>"
                        }
                    }
                }
            }
        }
    }
} 