qt_add_qml_module(
    MainMenu
    URI MainMenu
    QML_FILES
    MainMenu.qml
)

target_link_libraries(
    MainMenu
    PRIVATE
    Game
    GameWindow
)

