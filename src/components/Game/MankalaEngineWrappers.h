#pragma once

#include <QQmlEngine>

namespace MankalaEngineWrappers {
QML_ELEMENT
Q_NAMESPACE

enum Player { PLAYER_1, PLAYER_2 };
Q_ENUM_NS(Player)

enum Opponent { RANDOM, MINIMAX, MTDF };
Q_ENUM_NS(Opponent)

enum Variant { BOHNENSPIEL, OWARE, PALLANGULI };
Q_ENUM_NS(Variant)

enum GameResult { WON, LOST, TIE };
Q_ENUM_NS(GameResult)

} // namespace MankalaEngineWrappers

