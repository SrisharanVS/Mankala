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
	width: screenWidth
	height: screenHeight
	property int pitCount: boardName === "Oware" ? 4 :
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
		width: parent.width * 0.95
		height: parent.height * 0.2
		color: "green"
		anchors.centerIn: parent
		radius: 20

		Row {
			anchors.fill: parent
			anchors.top: parent.top
			anchors.topMargin: (board.height - (2 * board.width * 0.12 * 0.8) - pitsCol.spacing)/2
			anchors.bottomMargin: (board.height - (2 * board.width * 0.12 * 0.8) - pitsCol.spacing)/2

			Rectangle {
				id: leftStore
				width: (board.width - (6 * board.width * 0.12 * 0.8) - (5 * pitsUp.spacing))/2
				height: parent.height
				color: "blue"

				Rectangle {
					width: board.width * 0.8 * 0.12
					height: width * 2
					radius: width/2
					color: "red"
					anchors.centerIn: parent

					Text {
						color: "black"
						font.pixelSize: 24
						text: game.board[0]
						anchors.centerIn: parent
					}
				}
			}

			Rectangle {
				id: pits
				width: pitsCol.implicitWidth
				height: pitsCol.implicitHeight
				color: "white"
				Column {
					id:pitsCol
					// anchors.fill: parent
					spacing: 10

					Row {
						id: pitsUp
						// layoutDirection: Qt.RightToLeft
						// Layout.fillWidth: true
						spacing: 10
						// anchors.horizontalCenter: parent.horizontalCenter

						Repeater {
							model: 6

							Rectangle {

								id: holeUp
								width: board.width * 0.12 * 0.8
								height: width
								radius: width/2
								color: "red"
								// border.color: "black"
								// border.width: width * 0.1
								MouseArea {
									anchors.fill: parent
									enabled: opponent !== "ai"
									onClicked: {
										game.player2Turn(pitCount - index - 1)
									}
								}

								Text {
									color: "black"
									font.pixelSize: 24
									text: game.board[2 * pitCount - index - 1 + 1]
									anchors.centerIn: parent
								}
							}
						}
					}

					Row {
						id: pitsDown
						layoutDirection: Qt.LeftToRight
						// Layout.fillWidth: true
						spacing: 10
						// anchors.horizontalCenter: parent.horizontalCenter

						Repeater {
							model: 6

							Rectangle {
								id: holeDown
								width: board.width * 0.12 * 0.8
								height: width
								radius: width/2
								color: "red"
								// border.color: "black"
								// border.width: width * 0.1

								MouseArea {
									anchors.fill: parent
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
									font.pixelSize: 24
									text: game.board[index + 1]
									anchors.centerIn: parent
								}
							}
						}
					}
				}
			}

			Rectangle {
				id: rightStore
				width: (board.width - (6 * board.width * 0.12 * 0.8) - (5 * pitsDown.spacing))/2
				height: parent.height
				color: "blue"

				Rectangle {
					width: board.width * 0.8 * 0.12
					height: width * 2
					radius: width/2
					color: "red"
					anchors.centerIn: parent
					Text {
						color: "black"
						font.pixelSize: 24
						text: game.board[13]
						anchors.centerIn: parent
					}
				}
			}
		}
	}
}


