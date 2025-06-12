import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

Window {
	visible: true
	width: Screen.width
	height: Screen.height
	title: "Mankala"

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
						text: "0"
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
						layoutDirection: Qt.LeftToRight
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
								Text {
									color: "black"
									text: "0"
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
								Text {
									color: "black"
									text: "0"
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
						text: "0"
						anchors.centerIn: parent
					}
				}
			}
		}
	}
}

// anchors.leftMargin: (board.width - (6 * pits.width * 0.12) - ( 5 * pitsCol.spacing))/2
// anchors.rightMargin: (board.width - (6 * pits.width * 0.12) - ( 5 * pitsCol.spacing))/2
