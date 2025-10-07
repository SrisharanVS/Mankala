/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include "MankalaEngineWrappers.h"
#include <QObject>
#include <QVariantList>
#include <bohnenspielrules.h>
#include <pallangulirules.h>
#include <iostream>
#include <mankalaengine.h>
#include <memory>
#include <moveselection.h>
#include <owarerules.h>
#include <rules.h>
#include <utility>

class Game : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList board READ getBoard NOTIFY boardChanged)
  public:
    Game();
    QVariantList getBoard() const;

    Q_INVOKABLE void setVariantType(const QString& variantName);
    Q_INVOKABLE void setOpponent(const QString& opponent);

    bool isValidMove(int move);

    Q_INVOKABLE void player1Turn(int move);
    Q_INVOKABLE void player2Turn(int move);

    Q_INVOKABLE void isGameOver(const QString& player);
    MankalaEngineWrappers::Player finishGame(const QString& decider);
  public slots:
    void applyXmppMove(const int move, const QString& player);

  Q_SIGNALS:
    void boardChanged();
    void gameOver(MankalaEngineWrappers::Player winner);

  private:
    QVariantList m_board;
    MankalaEngine::Player m_player1;
    MankalaEngine::Player m_player2;
    MankalaEngine::Player winner;
    std::unique_ptr<MankalaEngine::Board> o_board;
    std::unique_ptr<MankalaEngine::Rules> o_rules;
    std::unique_ptr<MankalaEngine::MankalaEngine> o_engine;
    MankalaEngineWrappers::Variant m_variant;
    MankalaEngineWrappers::OpponentType m_opponent;
    MankalaEngineWrappers::AIOpponent m_aiOpponent =
        MankalaEngineWrappers::AIOpponent::MINIMAX;
    int pitCount;
    bool playerTurn = true;
};
