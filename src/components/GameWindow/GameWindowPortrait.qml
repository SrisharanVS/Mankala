/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import Mankala 1.0
// import Game 1.0

Rectangle {
	property int screenWidth: 0
	property int screenHeight: 0
	property string boardName: ""
	property string player: ""
	property var xmppClass
	width: screenWidth
	height: screenHeight
    color: Kirigami.Theme.backgroundColor
	property int pitCount: boardName === "Oware" ? 6:
						   boardName === "Pallanguli" ? 7 :
						   boardName === "Bohnenspiel" ? 6 : 6
	property string opponent: ""

	Component.onCompleted: {
		game.setVariantType(boardName)
		game.setOpponent(opponent)
	}


	Dialog {
		id: gameOverDialog
		// title: "Game Over"
		// modality: Qt.ApplicationModal
		anchors.centerIn: parent
		standardButtons: Dialog.Ok
		visible: false

		onAccepted: {
			// window.stack.pop()
		}

		contentItem: Text {
			text: "Game has ended."
			padding: 10
		}
	}

	Connections {
		target: xmpp
		onNotMyTurn: () => {
			notMyTurnPopup.showMessage("It's not your turn!")
		}
		onGameMoveReceived: () => {
			myTurnPopup.showMessage("It's your turn!")
		}
	}

	Popup {
		id: notMyTurnPopup
		width: 220
		height: 50
		modal: false
		focus: false
		x: (parent.width - width) / 2
		y: parent.height - height - 80
		opacity: 0.0
		background: Rectangle {
			color: "red"
			radius: 8
			opacity: 0.85
		}

		contentItem: Text {
			anchors.centerIn: parent
			color: "white"
			text: "Not your turn!"
		}

		function showMessage(messageText) {
			contentItem.text = messageText
			open()
			fadeInOut.start()
		}

		SequentialAnimation {
			id: fadeInOut
			PropertyAnimation { target: notMyTurnPopup; property: "opacity"; from: 0; to: 1; duration: 200 }
			PauseAnimation { duration: 1500 }
			PropertyAnimation { target: notMyTurnPopup; property: "opacity"; from: 1; to: 0; duration: 400 }
			ScriptAction { script: notMyTurnPopup.close() }
		}
	}

	Popup {
		id: myTurnPopup
		width: 220
		height: 50
		modal: false
		focus: false
		x: (parent.width - width) / 2
		y: parent.height - height - 80
		opacity: 0.0
		background: Rectangle {
			color: "green"
			radius: 8
			opacity: 0.85
		}

		contentItem: Text {
			anchors.centerIn: parent
			color: "white"
			text: "Your turn!"
		}

		function showMessage(messageText) {
			contentItem.text = messageText
			open()
			fadeInOut2.start()
		}

		SequentialAnimation {
			id: fadeInOut2
			PropertyAnimation { target: myTurnPopup; property: "opacity"; from: 0; to: 1; duration: 200 }
			PauseAnimation { duration: 1500 }
			PropertyAnimation { target: myTurnPopup; property: "opacity"; from: 1; to: 0; duration: 400 }
			ScriptAction { script: myTurnPopup.close() }
		}
	}

	Connections {
		target: game
		onGameOver:(winner) => {
					   if(winner === Enums.PLAYER_1) {
						   console.log("Game over! Winner: Player 1")
						   gameOverDialog.title = `Game Over - Player1 Wins!`
						   gameOverDialog.visible = true
					   }
					   else if(winner === Enums.PLAYER_2) {
						   console.log("Game over! Winner: Player 2")
						   gameOverDialog.title = `Game Over - Player2 Wins!`
						   gameOverDialog.visible = true
					   }
		}
	}

	Rectangle {
		id: backButton
		width: 100
		height: 40
		color: "lightgray"
		radius: 8
		anchors.top: parent.top
		anchors.topMargin: 20
		anchors.left: parent.left
		anchors.leftMargin: 20
		anchors.horizontalCenter: parent.horizontalCenter

		Text {
			text: "Back"
			anchors.centerIn: parent
			font.pixelSize: 16
		}

		MouseArea {
			anchors.fill: parent
			onClicked: {
				window.stack.pop()
			}
			cursorShape: Qt.PointingHandCursor
		}
	}

	Rectangle {

		id: board
		property real imageAspectRatio: 2816.0 / 1536.0
		property real maxWidth: parent.width * 0.98
		property real maxHeight: parent.height * 0.95
		property real calculatedWidth: Math.min(maxWidth, maxHeight * imageAspectRatio)
		property real calculatedHeight: calculatedWidth / imageAspectRatio
		property real beadSize: calculatedHeight * 0.05
		width: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? calculatedWidth : parent.width * 0.95
		height: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? calculatedHeight : parent.height * 0.5
		color: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? "transparent" : "#a1561a"
		anchors.centerIn: parent
		radius: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? 0 : 20
		clip: true
        Image {
            anchors.fill: parent
            source: boardName === "Pallanguli" ? "pallanguzhi-board.png" : (boardName === "Oware" ? "oware-board.png" : "bohnenspiel-board.png")
            visible: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli")
            fillMode: Image.Stretch
        }

		Rectangle {
			id: leftStore
			x: boardName === "Pallanguli" ? parent.width * 0.030 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.0302 : 0
			y: boardName === "Pallanguli" ? parent.height * 0.10 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.height * 0.13 : 0
			width: boardName === "Pallanguli" ? parent.width * 0.10 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.087 : parent.width * 0.1
			height: boardName === "Pallanguli" ? parent.height * 0.80 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.height * 0.74 : parent.height
			color: "transparent"

			Rectangle {
				width: parent.width * 0.8
				height: parent.height * 0.5
				anchors.centerIn: parent
				color: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? "transparent" : "brown"
				radius: 20
                Repeater {
                    model: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (player === "Player 1" ? game.board[2 * pitCount + 1] : game.board[0]) : 0
                    Image {
                        property int seedCount: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (player === "Player 1" ? game.board[2 * pitCount + 1] : game.board[0]) : 1
                        // Grid layout: compute optimal cols/rows to fill the right 60% of this box
                        property real areaW: parent.width * 0.45
                        property real areaH: parent.height * 0.72
                        property real originX: parent.width * 0.50   // firmly right side (50% to 95%)
                        property real originY: parent.height * 0.14
                        property int cols: Math.max(1, Math.round(Math.sqrt(seedCount * areaW / Math.max(1, areaH))))
                        property int rows: Math.max(1, Math.ceil(seedCount / cols))
                        property int col: index % cols
                        property int row: Math.floor(index / cols)
                        property real cellW: areaW / Math.max(1, cols)
                        property real cellH: areaH / Math.max(1, rows)
                        // organic jitter so seeds look scattered, not mechanical
                        property real jx: ((index * 7 + col * 3) % 7 - 3) / 3.0 * cellW * 0.40
                        property real jy: ((index * 11 + row * 5) % 7 - 3) / 3.0 * cellH * 0.40
                        x: originX + col * cellW + cellW * 0.5 - width / 2 + jx
                        y: originY + row * cellH + cellH * 0.5 - height / 2 + jy
                        height: board.beadSize
                        width: board.beadSize
                        source: "seed.png"
                        rotation: (index * 47) % 360
                    }
                }

 				Kirigami.Heading {
 					color: Kirigami.Theme.textColor
                    level: 1
 					text: player === "Player 1" ? game.board[2 * pitCount + 1] : game.board[0]
 					font.pixelSize: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? 40 : 32
                    font.bold: true
                    font.weight: Font.Bold
 					anchors.horizontalCenter: parent.horizontalCenter
                    anchors.horizontalCenterOffset: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? -parent.width * 0.7 : 0
                    anchors.verticalCenter: parent.verticalCenter
 				}
			}
		}

		Rectangle {
			id: pits
			x: boardName === "Pallanguli" ? parent.width * 0.165 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.145 : leftStore.width
			width: boardName === "Pallanguli" ? parent.width * 0.67 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.71 : parent.width * 0.8
			height: parent.height
			color: "transparent"

			Rectangle {
				id:pitsTop
				height: parent.height / 2
				width: parent.width
				anchors.top: parent.top
				color: "transparent"

				Rectangle {
					id: blank1
					width: parent.width
					height: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? parent.height * 0.428 : parent.height * 0.25
					color: "transparent"
				}

				Item {
					anchors.fill: parent

					Repeater {
						model: pitCount

						Rectangle {
							property int pitIndex: index
							property real pitSize: boardName === "Pallanguli" ? pitsTop.height * 0.36 : (boardName === "Bohnenspiel" || boardName === "Oware") ? pitsTop.height * 0.48 : pitsTop.height * 0.5
							property real startX: boardName === "Pallanguli" ? parent.width * 0.01 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.02 : 0
							property real pitSpacing: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (parent.width - startX * 2 - pitSize) / (pitCount - 1) : (parent.width - pitSize) / (pitCount - 1)
							
							x: player === "Player 1" ? startX + index * pitSpacing : parent.width - startX - pitSize - index * pitSpacing
							y: boardName === "Pallanguli" ? parent.height * 0.52 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.height * 0.48 : parent.height * 0.25
							width: pitSize
							height: pitSize
							radius: width / 2
							color: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? "transparent" : "brown"

							MouseArea {
								anchors.fill: parent
								enabled: opponent === "human"
								onClicked: {
									if(player === "Player 1") {
										game.player2Turn(2 * pitCount - index - 1)
									}
									else {
										game.player1Turn(index)
									}
								}
							}

							Item {
								anchors.fill: parent
								clip: true
								Repeater {
									model: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (player === "Player 1" ? game.board[2 * pitCount - index] : game.board[index + 1]) : 0
									Image {
										property real seed1: ((index + pitIndex) * 7 + 3) % 11 / 11.0
										property real seed2: ((index + pitIndex) * 13 + 5) % 11 / 11.0
										x: parent.width * 0.20 + seed1 * parent.width * 0.40
										y: parent.height * 0.20 + seed2 * parent.height * 0.40
										height: Math.min(board.beadSize, parent.width * 0.28)
										width: height
										source: "seed.png"
										rotation: seed1 * 360
									}
								}
							}

							Kirigami.Heading {
								color: Kirigami.Theme.textColor
                                level: 1
								font.pixelSize: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? 40 : 32
                                font.bold: true
                                font.weight: Font.Bold
								text: player === "Player 1" ? game.board[2 * pitCount - index] : game.board[index + 1]
								anchors.horizontalCenter: parent.horizontalCenter
                                y: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? -height - 15 : parent.height - height + 12
							}

						}
					}
				}
			}

			Item {
				anchors.centerIn: parent
				width: bohnenspielText.width
				height: bohnenspielText.height
				visible: boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli"
				z: 10

				Text {
					text: boardName === "Pallanguli" ? "Pallanguzhi" : boardName
					font.family: "DejaVu Serif"
					font.pixelSize: parent.parent.height * 0.05
					font.bold: true
					font.weight: Font.Black
					color: "#D49A6A"
					anchors.centerIn: parent
					anchors.horizontalCenterOffset: 1
					anchors.verticalCenterOffset: 1
				}

				Text {
					text: boardName === "Pallanguli" ? "Pallanguzhi" : boardName
					font.family: "DejaVu Serif"
					font.pixelSize: parent.parent.height * 0.05
					font.bold: true
					font.weight: Font.Black
					color: "#210F04"
					anchors.centerIn: parent
					anchors.horizontalCenterOffset: -1
					anchors.verticalCenterOffset: -1
				}

				Text {
					id: bohnenspielText
					text: boardName === "Pallanguli" ? "Pallanguzhi" : boardName
					font.family: "DejaVu Serif"
					font.pixelSize: parent.parent.height * 0.05
					font.bold: true
					font.weight: Font.Black
					color: "#5C2E16"
					anchors.centerIn: parent
				}
			}

			Rectangle {
				id: pitsBottom
				height: parent.height / 2
				width: parent.width
				anchors.bottom: parent.bottom
				color: "transparent"

				Rectangle {
					id: blank2
					width: parent.width
					height: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? parent.height * 0.20 : parent.height * 0.25
					color: "transparent"
				}

			Item {
					anchors.fill: parent

					Repeater {
						model: pitCount

						Rectangle {
							property int pitIndex: index
							property real pitSize: boardName === "Pallanguli" ? pitsBottom.height * 0.36 : (boardName === "Bohnenspiel" || boardName === "Oware") ? pitsBottom.height * 0.48 : pitsBottom.height * 0.5
							property real startX: boardName === "Pallanguli" ? parent.width * 0.01 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.02 : 0
							property real pitSpacing: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (parent.width - startX * 2 - pitSize) / (pitCount - 1) : (parent.width - pitSize) / (pitCount - 1)
							
							x: player === "Player 1" ? startX + index * pitSpacing : parent.width - startX - pitSize - index * pitSpacing
							y: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? parent.height * 0.04 : parent.height * 0.25
							width: pitSize
							height: pitSize
							radius: width / 2
							color: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? "transparent" : "brown"

							MouseArea {
								anchors.fill: parent
								onClicked: {
									if(opponent === "xmpp") {
										if(player === "Player 1") {
											xmpp.sendGameMove(player, index.toString())
											return
										}
										else {
											xmpp.sendGameMove(player, (2 * pitCount - index - 1).toString())
											return
										}
									}
									if(player === "Player 1") {
										game.player1Turn(index)
									}
									else {
										game.player2Turn(2 * pitCount - index - 1)
									}

									if (opponent === "ai") {
										game.player2Turn(-1)
									}
								}
							}

							Item {
								anchors.fill: parent
								clip: true
								Repeater {
									model: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (player === "Player 1" ? game.board[index + 1] : game.board[2 * pitCount - index]) : 0
									Image {
										property real seed1: ((index + pitIndex) * 7 + 3) % 11 / 11.0
										property real seed2: ((index + pitIndex) * 13 + 5) % 11 / 11.0
										x: parent.width * 0.20 + seed1 * parent.width * 0.40
										y: parent.height * 0.20 + seed2 * parent.height * 0.40
										height: Math.min(board.beadSize, parent.width * 0.28)
										width: height
										source: "seed.png"
										rotation: seed1 * 360
									}
								}
							}

							Kirigami.Heading {
								color: Kirigami.Theme.textColor
                                level: 1
								font.pixelSize: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? 40 : 32
                                font.bold: true
                                font.weight: Font.Bold
								text: player === "Player 1" ? game.board[index + 1] : game.board[2 * pitCount - index]
								anchors.horizontalCenter: parent.horizontalCenter
                                y: boardName === "Pallanguli" ? parent.height + 60 : ((boardName === "Bohnenspiel" || boardName === "Oware") ? parent.height + 15 : parent.height - height + 12)
							}

						}
					}
				}
			}
		}

		Rectangle {
			id: rightStore
			x: boardName === "Pallanguli" ? parent.width * 0.870 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.883 : parent.width * 0.9
			y: boardName === "Pallanguli" ? parent.height * 0.10 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.height * 0.13 : 0
			width: boardName === "Pallanguli" ? parent.width * 0.10 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.width * 0.087 : parent.width * 0.1
			height: boardName === "Pallanguli" ? parent.height * 0.80 : (boardName === "Bohnenspiel" || boardName === "Oware") ? parent.height * 0.74 : parent.height
			color: "transparent"

			Rectangle {
				width: parent.width * 0.8
				height: parent.height * 0.5
				anchors.centerIn: parent
				color: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? "transparent" : "brown"
				radius: 20
                Repeater {
                    model: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (player === "Player 1" ? game.board[0] : game.board[2 * pitCount + 1]) : 0
                    Image {
                        property int seedCount: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? (player === "Player 1" ? game.board[0] : game.board[2 * pitCount + 1]) : 1
                        // Grid layout: fill the left side of this box
                        property real areaW: parent.width * 0.45
                        property real areaH: parent.height * 0.72
                        property real originX: parent.width * 0.05   // firmly left side (5% to 50%)
                        property real originY: parent.height * 0.14
                        property int cols: Math.max(1, Math.round(Math.sqrt(seedCount * areaW / Math.max(1, areaH))))
                        property int rows: Math.max(1, Math.ceil(seedCount / cols))
                        property int col: index % cols
                        property int row: Math.floor(index / cols)
                        property real cellW: areaW / Math.max(1, cols)
                        property real cellH: areaH / Math.max(1, rows)
                        property real jx: ((index * 7 + col * 3) % 7 - 3) / 3.0 * cellW * 0.40
                        property real jy: ((index * 11 + row * 5) % 7 - 3) / 3.0 * cellH * 0.40
                        x: originX + col * cellW + cellW * 0.5 - width / 2 + jx
                        y: originY + row * cellH + cellH * 0.5 - height / 2 + jy
                        height: board.beadSize
                        width: board.beadSize
                        source: "seed.png"
                        rotation: (index * 47) % 360
                    }
                }

				Kirigami.Heading {
					color: Kirigami.Theme.textColor
                    level: 1
					text: player === "Player 1" ? game.board[0] : game.board[2 * pitCount + 1]
					font.pixelSize: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? 40 : 32
                    font.bold: true
                    font.weight: Font.Bold
					anchors.horizontalCenter: parent.horizontalCenter
                    anchors.horizontalCenterOffset: (boardName === "Bohnenspiel" || boardName === "Oware" || boardName === "Pallanguli") ? parent.width * 0.7 : 0
                    anchors.verticalCenter: parent.verticalCenter
				}
			}
		}

	}
}
