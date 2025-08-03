# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

qt_add_qml_module(
	GameWindow
	URI GameWindow
    	QML_FILES
	GameWindowPortrait.qml
	GameWindowLandscape.qml
)

target_link_libraries(
	GameWindow
)


