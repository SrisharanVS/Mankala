# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

qt_add_executable(MankalaNextGen main.cpp)

qt_add_qml_module(
    	MankalaNextGen
    	URI app
    	QML_FILES
	    Main.qml
)

target_link_libraries(
	MankalaNextGen
    	PRIVATE
	Game
	MainMenu
	# LoadingScreen
    	Qt6::Core
	Qt6::Qml
    	Qt6::Quick
)
