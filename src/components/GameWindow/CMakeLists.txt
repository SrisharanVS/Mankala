# SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later


set_source_files_properties(../../../images/seed.png PROPERTIES QT_RESOURCE_ALIAS "seed.png")
set_source_files_properties(../../../images/bohnenspiel-board.png PROPERTIES QT_RESOURCE_ALIAS "bohnenspiel-board.png")
set_source_files_properties(../../../images/oware-board.png PROPERTIES QT_RESOURCE_ALIAS "oware-board.png")
set_source_files_properties(../../../images/pallanguzhi-board.png PROPERTIES QT_RESOURCE_ALIAS "pallanguzhi-board.png")

qt_add_qml_module(
	GameWindow
	URI GameWindow
    	QML_FILES
	GameWindowPortrait.qml
	GameWindowLandscape.qml
    RESOURCES
    ../../../images/bohnenspiel-board.png
    ../../../images/oware-board.png
    ../../../images/pallanguzhi-board.png
    ../../../images/seed.png
)

target_link_libraries(
	GameWindow
)


