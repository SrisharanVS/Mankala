#include "MankalaEngineWrappers.h"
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

class Game : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList board READ getBoard NOTIFY boardChanged)
    // Q_PROPERTY()
    // Q_PROPERTY(MankalaEngine Wrappers::Variant variant READ getVariant WRITE setVariant)
public:
    Game();
    QVariantList getBoard() const;

    Q_INVOKABLE void setVariantType(const QString& variantName);

    bool isValidMove(int move);

    Q_INVOKABLE void player1Turn(int move);
    Q_INVOKABLE void player2Turn(int move);

    Q_INVOKABLE void isGameOver(const QString& player);
    MankalaEngineWrappers::Player finishGame(const QString& decider);

    MankalaEngineWrappers::Variant variant() const;
    void setVariant(MankalaEngineWrappers::Variant variant);

    QML_ELEMENT;
    struct GameImpl;
    GameImpl* _impl;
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
    MankalaEngineWrappers::Variant m_variant;
    int pitCount;
    bool playerTurn = true;
};
