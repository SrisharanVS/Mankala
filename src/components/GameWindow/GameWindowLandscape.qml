/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import Mankala 1.0
import Game 1.0

Rectangle {
	property int screenWidth: 0
	property int screenHeight: 0
	property string boardName: ""
	property string player: ""
	width: screenWidth
	height: screenHeight
	property int pitCount: boardName === "Oware" ? 6 :
						   boardName === "Pallanguli" ? 7 :
						   boardName === "Bohnenspiel" ? 6 : 6
	property string opponent: ""

	Game {
		id: game
		Component.onCompleted: {
			game.setVariantType(boardName)
			game.setOpponent(opponent)
		}
	}

	Dialog {
		id: gameOverDialog
		// title: "Game Over"
		// modality: Qt.ApplicationModal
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
		id: blank1
		height: parent.height * 0.05
		width: parent.width
	}

	Rectangle {
		id: blank2
		width: parent.width * 0.05
		height: parent.height
		anchors.top: blank1.bottom
		anchors.left: parent.left
	}

	Rectangle {
		// anchors.topMargin: parent.height * 0.05
		// anchors.bottomMargin: parent.height * 0.02
		// anchors.leftMargin: parent.width * 0.05
		// anchors.rightMargin: parent.width * 0.02
		anchors.top: blank1.bottom
		anchors.left:  blank2.right
		width: parent.width * 0.75
		height: parent.height * 0.85
		radius: 20
		// anchors.fill: parent
		color: "#a1561a"

		Column {
			id: board
			anchors.fill: parent

			Rectangle {
				width: parent.width
				height: parent.height * 0.1
				color: "transparent"

				Rectangle {
					width: parent.width * 0.5
					height: parent.height * 0.8
					anchors.centerIn: parent
					color: "brown"
					radius: 20

					Text {
						color: "black"
						rotation: 90
						text: game.board[13]
						// text: "1"
						font.pixelSize: 24
						anchors.centerIn: parent
					}
				}
			}

			Row {
				width: parent.width
				height: parent.height * 0.8
				// anchors.fill: parent

				Column {
					id: leftCol
					width: parent.width/2
					height: parent.height
					property real pitSize: parent.width * 0.2
					spacing: (height - (pitCount * pitSize)) / (pitCount - 1)

					Repeater {
						model: pitCount

						Rectangle {
							width: leftCol.pitSize
							height: width
							radius: width / 2
							color: "brown"
							anchors.horizontalCenter: parent.horizontalCenter

							MouseArea {
								anchors.fill: parent
								enabled: true // Always enabled for player1
								onClicked: {
									game.player1Turn(index)
									if (opponent === "ai") {
										// For AI, immediately trigger player2Turn after player1Turn
										game.player2Turn(-1) // -1: dummy, engine will select
									}
								}
							}

							Text {
								color: "black"
								rotation: 90
								font.pixelSize: 24
								// text: pitCount
								text: game.board[index + 1]
								anchors.centerIn: parent
							}

						}
					}
				}

				Column {
					id: rightCol
					width: parent.width/2
					height: parent.height
					property int pitSize: parent.width * 0.2
					spacing: (height - (pitCount * pitSize)) / (pitCount - 1)

					Repeater {
						model: pitCount

						Rectangle {
							width: rightCol.pitSize
							height: width
							radius: width / 2
							color: "brown"
							anchors.horizontalCenter: parent.horizontalCenter

							MouseArea {
								anchors.fill: parent
								enabled: opponent !== "ai"
								onClicked: {
									game.player2Turn(pitCount - index - 1)
								}
							}

							Text {
								color: "black"
								rotation: 90
								font.pixelSize: 24
								// text: pitCount
								text: game.board[2 * pitCount - index - 1 + 1]
								anchors.centerIn: parent
							}
						}
					}
				}
			}

			Rectangle {
				// Layout.alignment: Qt.AlignHCenter
				width: parent.width
				height: parent.height * 0.1
				color: "transparent"

				Rectangle {
					width: parent.width * 0.5
					height: parent.height * 0.8
					anchors.centerIn: parent
					color: "brown"
					radius: 20

					Text {
						color: "black"
						rotation: 90
						text: game.board[0]
						// text: "0"
						font.pixelSize: 24
						anchors.centerIn: parent
					}
				}
			}
		}
	}
	Rectangle {
		id: backButton
		width: 40
		height: 100
		color: "lightgray"
		radius: 8
		anchors.right: parent.right
		anchors.verticalCenter: parent.verticalCenter

		Text {
			text: "Back"
			anchors.centerIn: parent
			rotation: 90
			font.pixelSize: 16
			transformOrigin: Item.Center
		}

		MouseArea {
			anchors.fill: parent
			onClicked: {
				window.stack.pop()
			}
			cursorShape: Qt.PointingHandCursor
		}
	}
}
