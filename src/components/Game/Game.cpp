/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include "Game.h"
#include "MankalaEngineWrappers.h"
#include <QDebug>
#include <QObject>
#include <QVariantList>
#include <bohnenspielrules.h>
#include <iostream>
#include <mankalaengine.h>
#include <memory>
#include <moveselection.h>
#include <owarerules.h>
#include <rules.h>
#include <utility>

Game::Game() : QObject() {
    m_player1 = MankalaEngine::player_1;
    m_player2 = MankalaEngine::player_2;
}

bool Game::isValidMove(int move) {
    // if (!o_board)
    //     return false;

    qDebug() << "CHECKING VALIDITY OF MOVE:" << move;
    qDebug() << "NO OF COUNTERS:" << o_board->holes.at(move);
    return o_board->holes.at(move) != 0;
}

QVariantList Game::getBoard() const {
    QVariantList padded = m_board;
    if (o_board) {
        padded.prepend(o_board->stores.at(m_player1));
        padded.append(o_board->stores.at(m_player2));
    } else {
        // Return default board if o_board is not initialized
        padded.prepend(QVariant(0));
        padded.append(QVariant(0));
    }
    // for(int i=0;i<12;i++)
    // {
    //     qDebug() << o_board.holes.at(i) << " ";
    // }
    return padded;
}

void Game::setVariantType(const QString& variantName) {
    if (variantName == "Bohnenspiel") {
        o_board = std::make_unique<MankalaEngine::BohnenspielBoard>();
        o_rules = std::make_unique<MankalaEngine::BohnenspielRules>();
        m_variant = MankalaEngineWrappers::BOHNENSPIEL;
        pitCount = 6;
        m_board.fill(QVariant(6), 12);
        playerTurn = true;
    } else if (variantName == "Oware") {
        o_board = std::make_unique<MankalaEngine::OwareBoard>();
        o_rules = std::make_unique<MankalaEngine::OwareRules>();
        m_variant = MankalaEngineWrappers::OWARE;
        pitCount = 6;
        m_board.fill(QVariant(4), 12);
        playerTurn = true;
    }
    // getBoard();
    else if(variantName == "Pallanguli") {
        o_board = std::make_unique<MankalaEngine::PallanguliBoard>();
        o_rules = std::make_unique<MankalaEngine::PallanguliRules>();
        pitCount = 7;
        m_board.fill(QVariant(6), 14);
        playerTurn = true;
    }
    Q_EMIT boardChanged();

    o_engine = std::make_unique<MankalaEngine::MankalaEngine>(MankalaEngine::miniMax);
}

void Game::setOpponent(const QString& opponent) {
    if (opponent == "human") {
        m_opponent = MankalaEngineWrappers::OpponentType::HUMAN;
    } else if (opponent == "ai") {
        m_opponent = MankalaEngineWrappers::OpponentType::AI;
    }
    // No need to re-initialize engine here
}

void Game::player1Turn(int move) {
    if (playerTurn == true && isValidMove(move)) {
        playerTurn = false;
        o_rules->move(move, m_player1, *o_board);

        for (int i = 0; i < 2 * pitCount; i++) {
            m_board[i] = o_board->holes.at(i);
        }
        Q_EMIT boardChanged();
        isGameOver("player1");
    }
}

void Game::player2Turn(int move) {
    std::cout << "THE MOVE:" << move << std::endl;
    if (playerTurn == false && m_opponent == MankalaEngineWrappers::OpponentType::AI) {
        if (o_engine && o_rules && o_board) {
            o_engine->play(m_player2, *o_rules, *o_board);
            for (int i = 0; i < 2 * pitCount; i++) {
                qDebug() << "AI Move: " << o_board->holes.at(i);
                m_board[i] = o_board->holes.at(i);
            }
            playerTurn = true;
            Q_EMIT boardChanged();
            isGameOver("player1");
        }
    } else if (playerTurn == false && isValidMove(move) && m_opponent == MankalaEngineWrappers::OpponentType::HUMAN) {
        playerTurn = true;
        std::cout << "INSIDE IF - THE MOVE:" << move << std::endl;
        std::cout << "PASSED THE IF CONDITION: " << move - pitCount << std::endl;
        o_rules->move(move - pitCount, m_player2, *o_board);

        for (int i = 0; i < 2 * pitCount; i++) {
            m_board[i] = o_board->holes.at(i);
        }
        Q_EMIT boardChanged();
        isGameOver("player1");
    }
}

void Game::isGameOver(const QString& player) {
    int count = 0;
    for (int i = 0; i < pitCount; i++) {
        // qDebug() << m_variant;
        // if(m_variant == MankalaEngineWrappers::OWARE) {
        //     if(o_board->holes.at(i) > 24)
        //     {
        //         Q_EMIT gameOver(MankalaEngineWrappers::PLAYER_1);
        //     }
        // }
        if (!isValidMove(i)) {
            qDebug() << "COUNT: " << count << Qt::endl;
            if (count < pitCount - 1) {
                count++;
            } else if (count == pitCount - 1) {
                MankalaEngineWrappers::Player winner = finishGame("player2");
                Q_EMIT gameOver(winner);
            }
        }
    }
    count = 0;
    for (int i = pitCount; i < 2 * pitCount; i++) {
        // if(m_variant == MankalaEngineWrappers::OWARE) {
        //     if(o_board->holes.at(i) > 24)
        //     {
        //         Q_EMIT gameOver(MankalaEngineWrappers::PLAYER_2);
        //     }
        // }
        if (!isValidMove(i)) {
            qDebug() << "COUNT: " << count << Qt::endl;
            if (count < pitCount - 1) {
                count++;
            } else if (count == pitCount - 1) {
                MankalaEngineWrappers::Player winner = finishGame("player1");
                Q_EMIT gameOver(winner);
            }
        }
    }
}

MankalaEngineWrappers::Player Game::finishGame(const QString& decider) {
    if (decider == "player1") {
        for (int i = 0; i < pitCount; i++) {
            o_board->stores.at(m_player1) += o_board->holes.at(i);
        }
        if (o_board->stores.at(m_player1) > o_board->stores.at(m_player2)) {
            return MankalaEngineWrappers::PLAYER_1;
        } else {
            return MankalaEngineWrappers::PLAYER_2;
        }
    } else if (decider == "player2") {
        for (int i = pitCount; i < 2 * pitCount; i++) {
            o_board->stores.at(m_player2) += o_board->holes.at(i);
        }
        if (o_board->stores.at(m_player1) > o_board->stores.at(m_player2)) {
            return MankalaEngineWrappers::PLAYER_1;
        } else {
            return MankalaEngineWrappers::PLAYER_2;
        }
    }
    Q_EMIT boardChanged();
    // return MankalaEngineWrappers::PLAYER_1;
}

void Game::applyXmppMove(const int move, const QString& player) {
    if(player == "Player 1") {
        player1Turn(move);
    }
    else if(player == "Player 2") {
        player2Turn(move);
    }
}
