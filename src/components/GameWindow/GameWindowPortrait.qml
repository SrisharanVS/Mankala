/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import Mankala 1.0
// import Game 1.0
// import XMPP 1.0

Rectangle {
	property int screenWidth: 0
	property int screenHeight: 0
	property string boardName: ""
	property string player: ""
	// property XMPP xmppClass
	width: screenWidth
	height: screenHeight
	property int pitCount: boardName === "Oware" ? 6:
						   boardName === "Pallanguli" ? 7 :
						   boardName === "Bohnenspiel" ? 6 : 6
	property string opponent: ""

	// Game {
	// 	id: game
		Component.onCompleted: {
			game.setVariantType(boardName)
			game.setOpponent(opponent)
		}
	// }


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
		onGameMoveSent: () => {
			myTurnPopup.hideMessage()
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
		closePolicy: Popup.NoAutoClose  // ✅ prevents it from closing on outside click
		x: (parent.width - width) / 2
		y: parent.height - height - 80
		opacity: 0.0

		// ✅ Transparent MouseArea to pass events through
		background: Rectangle {
			color: "green"
			radius: 8
			opacity: 0.85

			MouseArea {
				anchors.fill: parent
				acceptedButtons: Qt.NoButton   // ✅ ignore all clicks
				propagateComposedEvents: true  // ✅ pass events to underlying items
				onPressed: (event) => event.ignore()
			}
		}

		contentItem: Text {
			anchors.centerIn: parent
			color: "white"
			text: "Your turn!"
		}

		function showMessage(messageText) {
			contentItem.text = messageText
			open()
			fadeIn.start()
		}

		function hideMessage() {
			fadeOut.start()
		}

		// ✅ separate fade animations
		PropertyAnimation {
			id: fadeIn
			target: myTurnPopup
			property: "opacity"
			from: 0
			to: 1
			duration: 200
		}

		PropertyAnimation {
			id: fadeOut
			target: myTurnPopup
			property: "opacity"
			from: 1
			to: 0
			duration: 300
			onStopped: myTurnPopup.close()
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
				xmpp.leaveMuc()
				window.stack.pop()
			}
			cursorShape: Qt.PointingHandCursor
		}
	}

	Rectangle {

		id: board
		width: parent.width * 0.95
		height: parent.height * 0.5
		color: "#a1561a"
		anchors.centerIn: parent
		radius: 20

		Rectangle {
			id: leftStore
			anchors.left: parent.left
			width: parent.width * 0.1
			height: parent.height
			color: "transparent"

			Rectangle {
				width: parent.width * 0.8
				height: parent.height * 0.5
				anchors.centerIn: parent
				color: "brown"
				radius: 20

				Text {
					color: "black"
					text: player === "Player 1" ? game.board[2*pitCount + 1] : game.board[0]
					font.pixelSize: 24
					anchors.centerIn: parent
				}
			}
		}

		Rectangle {
			id: pits
			width: parent.width * 0.8
			height: parent.height
			anchors.left: leftStore.right
			anchors.right: rightStore.left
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
					height: parent.height * 0.25
					color: "transparent"
				}

				Row {
					anchors.top: blank1.bottom
					spacing: (parent.width - (pitCount * parent.height * 0.5)) / (pitCount - 1)
					layoutDirection: player == "Player 1" ? Qt.LeftToRight : Qt.RightToLeft

					Repeater {
						model: pitCount

						Rectangle {
							width: height
							height: parent.parent.height * 0.5
							radius: width / 2
							color: "brown"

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

							Text {
								color: "black"
								font.pixelSize: 24
								// text: pitCount
								text: player === "Player 1" ? game.board[2 * pitCount - index] : game.board[index + 1]
								anchors.centerIn: parent
							}

						}
					}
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
					height: parent.height * 0.25
					color: "transparent"
				}

				Row {
					anchors.top: blank2.bottom
					spacing: (parent.width - (pitCount * parent.height * 0.5)) / (pitCount - 1)
					layoutDirection: player == "Player 1" ? Qt.LeftToRight : Qt.RightToLeft

					Repeater {
						model: pitCount

						Rectangle {
							width: height
							height: parent.parent.height * 0.5
							radius: width / 2
							color: "brown"

							MouseArea {
								anchors.fill: parent
								enabled: true // Always enabled for player1
								onClicked: {
									if(opponent === "xmpp") {

										if(player === "Player 1") {
											// game.player1Turn(index)
											xmpp.sendGameMove(player, index.toString())
											return
										}
										else {
											// game.player2Turn(2 * pitCount - index - 1)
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
										// For AI, immediately trigger player2Turn after player1Turn
										game.player2Turn(-1) // -1: dummy, engine will select
									}
								}
							}

							Text {
								color: "black"
								font.pixelSize: 24
								// text: pitCount
								text: player === "Player 1" ? game.board[index + 1] : game.board[2 * pitCount - index]
								anchors.centerIn: parent
							}

						}
					}
				}
			}
		}

		Rectangle {
			id: rightStore
			anchors.right: parent.right
			width: parent.width * 0.1
			height: parent.height
			color: "transparent"

			Rectangle {
				width: parent.width * 0.8
				height: parent.height * 0.5
				anchors.centerIn: parent
				color: "brown"
				radius: 20

				Text {
					color: "black"
					text: player === "Player 1" ? game.board[0] : game.board[2*pitCount + 1]
					font.pixelSize: 24
					anchors.centerIn: parent
				}
			}
		}

	}
}
