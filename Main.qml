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

		Rectangle {
			width: parent.width
			height: parent.height - 50
			color: "transparent"
			anchors.centerIn: parent
			Row {
				anchors.fill: parent
				anchors.topMargin: 10

				Rectangle {
					width: parent.width * 0.1
					height: parent.height
					color: "blue"
				}

				Rectangle {
					width: parent.width * 0.8
					height: parent.height
					color: "white"
					Column {
						anchors.fill: parent
						spacing: 10

						Row {
							layoutDirection: Qt.LeftToRight
							Layout.fillWidth: true
							spacing: 10
							anchors.horizontalCenter: parent.horizontalCenter

							Repeater {
								model: 6

								Rectangle {
									width: parent.parent.width * 0.1
									height: width
									radius: width/2
									color: "red"
									border.color: "black"
									border.width: width * 0.1
								}
							}
						}

						Row {
							layoutDirection: Qt.LeftToRight
							Layout.fillWidth: true
							spacing: 10
							anchors.horizontalCenter: parent.horizontalCenter

							Repeater {
								model: 6

								Rectangle {
									width: parent.parent.width * 0.1
									height: width
									radius: width/2
									color: "red"
									border.color: "black"
									border.width: width * 0.1
								}
							}
						}
					}
				}

				Rectangle {
					width: parent.width * 0.1
					height: parent.height
					color: "blue"
				}
			}
		}
	}
}
