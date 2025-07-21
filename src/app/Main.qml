import QtQuick
import QtQuick.Controls
import MainMenu
import GameWindow

ApplicationWindow {
    id: window
    property alias stack: stackView
    title: "MankalaNextGen"
    visible: true
    width: Screen.width
    height: Screen.height

    StackView {
        id: stackView
        initialItem: MainMenu {
                    screenWidth: Screen.width
                    screenHeight: Screen.height
                }
        anchors.fill: parent
    }
}
