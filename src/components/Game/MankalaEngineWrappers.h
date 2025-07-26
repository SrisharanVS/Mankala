/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#pragma once

#include <QQmlEngine>

namespace MankalaEngineWrappers {
QML_ELEMENT
Q_NAMESPACE

enum Player { PLAYER_1, PLAYER_2 };
Q_ENUM_NS(Player)

enum AIOpponent { RANDOM, MINIMAX, MTDF };
Q_ENUM_NS(AIOpponent)

enum OpponentType { HUMAN, AI };
Q_ENUM_NS(OpponentType)

enum Variant { BOHNENSPIEL, OWARE, PALLANGULI };
Q_ENUM_NS(Variant)

enum GameResult { WON, LOST, TIE };
Q_ENUM_NS(GameResult)

} // namespace MankalaEngineWrappers

