qt_add_qml_module(
    Game
    URI Game
    VERSION 1.0
    SOURCES
    Game.cpp
    Game.h
    MankalaEngineWrappers.h
)

target_link_libraries(
    Game
    PRIVATE
    MankalaEngine::MankalaEngine
    Qt6::Core
    Qt6::Qml
    Qt6::Quick
)

