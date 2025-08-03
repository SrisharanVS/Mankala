# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

qt_add_library(Game STATIC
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

