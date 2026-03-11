/*
    SPDX-FileCopyrightText: 2025 Srisharan V S<srisharan.psgtech@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/

#include "../components/Game/Game.h"
#include "../components/MainMenu/SettingsManager.h"
#ifdef HAVE_QXMPP
#include "../components/MainMenu/EstablishXMPP.h"
#include <QXmppQt6/QXmppClient.h>
#endif
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <iostream>

#include <QByteArray>
#include <QCoreApplication>
#include <QDir>
#include <QEvent>
#include <QFile>
#include <QMouseEvent>
#include <QSoundEffect>
#include <QtMath>
#include <cstring>

class AudioController : public QObject
{
    Q_OBJECT
public:
    AudioController(QObject *parent = nullptr)
        : QObject(parent)
    {
        QString musicDir = QCoreApplication::applicationDirPath() + "/music";
        QDir().mkpath(musicDir);

        QString bgPath = musicDir + "/bg_music.wav";
        QString clickPath = musicDir + "/click.wav";

        // Only generate files once to avoid startup lag
        if (!QFile::exists(bgPath)) {
            createWavFile(generateBackground(), bgPath);
        }
        if (!QFile::exists(clickPath)) {
            createWavFile(generateClick(), clickPath);
        }

        // Use QSoundEffect for EVERYTHING to completely bypass
        // FFmpeg/QMediaPlayer streaming bugs. This loads the 1MB WAV entirely
        // into memory for flawless playback.
        m_bgEffect = new QSoundEffect(this);
        m_bgEffect->setSource(QUrl::fromLocalFile(bgPath));
        m_bgEffect->setLoopCount(QSoundEffect::Infinite);
        m_bgEffect->setVolume(1.0);
        m_bgEffect->play();

        m_clickEffect = new QSoundEffect(this);
        m_clickEffect->setSource(QUrl::fromLocalFile(clickPath));
        m_clickEffect->setVolume(1.0);
    }

    ~AudioController()
    {
    }

public slots:
    void triggerClick()
    {
        if (m_clickEffect) {
            m_clickEffect->play();
        }
    }

private:
    QSoundEffect *m_bgEffect;
    QSoundEffect *m_clickEffect;

    // Helper: write a single 16-bit LE sample into a byte array
    static void writeSample(QByteArray &buf, int index, double val)
    {
        // Clamp strictly to [-1, 1]
        if (val > 1.0)
            val = 1.0;
        if (val < -1.0)
            val = -1.0;

        // Scale to 16000 instead of 30000 or 32767.
        // This gives massive headroom (~6dB) to prevent any OS audio mixers,
        // EQs, or resamplers from mathematically clipping the DAC output.
        qint16 s = static_cast<qint16>(val * 16000.0);

        // Write as little-endian
        buf[index * 2] = static_cast<char>(s & 0xFF);
        buf[index * 2 + 1] = static_cast<char>((s >> 8) & 0xFF);
    }

    QByteArray generateBackground()
    {
        const int sampleRate = 44100;
        const int durationSecs = 16; // Longer loop = fewer loop boundaries
        const int numSamples = sampleRate * durationSecs;
        QByteArray pcm(numSamples * 2, '\0');

        const double twoPi = 2.0 * M_PI;

        // Frequencies that complete exact whole cycles in 16 seconds
        // (multiples of 0.0625 Hz) for perfectly seamless looping
        const double f1 = 65.5; // ~C2 bass
        const double f2 = 131.0; // ~C3
        const double f3 = 196.0; // ~G3 fifth
        const double f4 = 261.875; // ~C4 octave

        // Pentatonic melody sequence mapped across 16 seconds
        struct Note {
            double startTime;
            double duration;
            double freq;
        };
        QList<Note> melody = {
            {0.0, 1.0, 261.625},
            {1.0, 0.5, 392.0},
            {1.5, 0.5, 440.0},
            {2.0, 1.0, 329.625},
            {3.0, 1.0, 293.625},
            {4.0, 0.5, 261.625},
            {4.5, 0.5, 293.625},
            {5.0, 1.0, 329.625},
            {6.0, 1.0, 392.0},
            {7.0, 0.5, 523.25},
            {7.5, 0.5, 440.0},
            // Second half variation
            {8.0, 1.0, 261.625},
            {9.0, 0.5, 392.0},
            {9.5, 0.5, 440.0},
            {10.0, 1.0, 329.625},
            {11.5, 1.0, 293.625},
            {13.0, 1.5, 392.0},
            {14.5, 1.5, 261.625},
        };

        for (int i = 0; i < numSamples; ++i) {
            double t = (double)i / sampleRate;
            double val = 0.0;

            // Pure, clean sine wave layers - no harmonics, no distortion
            val += qSin(twoPi * f1 * t) * 0.12;
            val += qSin(twoPi * f2 * t) * 0.08;
            val += qSin(twoPi * f3 * t) * 0.06;
            val += qSin(twoPi * f4 * t) * 0.04;

            // Melody logic: strict sequencing with fast exponential decay
            // so we never have more than 2 notes overlapping at once
            for (const Note &note : melody) {
                double dt = t - note.startTime;
                if (dt >= 0.0 && dt < note.duration) {
                    // Smooth fade-in (20ms)
                    double fadeIn = (dt < 0.02) ? (dt / 0.02) : 1.0;
                    // Exponential decay for plucked/kalimba feel
                    double decay = qExp(-dt * 3.5);
                    double env = fadeIn * decay;

                    val += qSin(twoPi * note.freq * t) * env * 0.25;
                }
            }

            // Removed breathing modulation as it acts as an artificial
            // low-frequency DC offset.

            // Long fade-in (2s) at start, short fade-out (0.5s) at end
            // for absolutely smooth startup and seamless loop transition
            double fade = 1.0;
            if (t < 2.0)
                fade = t / 2.0;
            if ((durationSecs - t) < 0.5)
                fade = (durationSecs - t) / 0.5;
            val *= fade;

            writeSample(pcm, i, val);
        }
        return pcm;
    }

    QByteArray generateClick()
    {
        const int sampleRate = 44100;
        const double durationSecs = 0.12;
        const int numSamples = static_cast<int>(sampleRate * durationSecs);
        QByteArray pcm(numSamples * 2, '\0');

        const double twoPi = 2.0 * M_PI;
        for (int i = 0; i < numSamples; ++i) {
            double t = (double)i / sampleRate;

            // Smooth attack (5ms) to prevent initial pop
            double attack = (t < 0.005) ? (t / 0.005) : 1.0;
            // Quick exponential decay
            double decay = qExp(-t * 50.0);
            double env = attack * decay;

            // Simple rounded wood knock: low-mid frequency
            double val = qSin(twoPi * 350.0 * t) * env * 0.6;

            writeSample(pcm, i, val);
        }
        return pcm;
    }

    void createWavFile(const QByteArray &pcmData, const QString &fileName)
    {
        QFile file(fileName);
        if (!file.open(QIODevice::WriteOnly))
            return;

        const int sampleRate = 44100;
        const int numChannels = 1;
        const int bitsPerSample = 16;
        const int byteRate = sampleRate * numChannels * bitsPerSample / 8;
        const int blockAlign = numChannels * bitsPerSample / 8;
        const quint32 dataSize = pcmData.size();
        const quint32 chunkSize = 36 + dataSize;

        // Write the entire header as raw bytes to avoid any QDataStream issues
        unsigned char header[44];
        // "RIFF"
        header[0] = 'R';
        header[1] = 'I';
        header[2] = 'F';
        header[3] = 'F';
        // ChunkSize (little-endian)
        header[4] = chunkSize & 0xFF;
        header[5] = (chunkSize >> 8) & 0xFF;
        header[6] = (chunkSize >> 16) & 0xFF;
        header[7] = (chunkSize >> 24) & 0xFF;
        // "WAVE"
        header[8] = 'W';
        header[9] = 'A';
        header[10] = 'V';
        header[11] = 'E';
        // "fmt "
        header[12] = 'f';
        header[13] = 'm';
        header[14] = 't';
        header[15] = ' ';
        // Subchunk1Size = 16
        header[16] = 16;
        header[17] = 0;
        header[18] = 0;
        header[19] = 0;
        // AudioFormat = 1 (PCM)
        header[20] = 1;
        header[21] = 0;
        // NumChannels = 1
        header[22] = 1;
        header[23] = 0;
        // SampleRate = 44100
        header[24] = sampleRate & 0xFF;
        header[25] = (sampleRate >> 8) & 0xFF;
        header[26] = (sampleRate >> 16) & 0xFF;
        header[27] = (sampleRate >> 24) & 0xFF;
        // ByteRate
        header[28] = byteRate & 0xFF;
        header[29] = (byteRate >> 8) & 0xFF;
        header[30] = (byteRate >> 16) & 0xFF;
        header[31] = (byteRate >> 24) & 0xFF;
        // BlockAlign
        header[32] = blockAlign & 0xFF;
        header[33] = (blockAlign >> 8) & 0xFF;
        // BitsPerSample
        header[34] = bitsPerSample & 0xFF;
        header[35] = (bitsPerSample >> 8) & 0xFF;
        // "data"
        header[36] = 'd';
        header[37] = 'a';
        header[38] = 't';
        header[39] = 'a';
        // Subchunk2Size
        header[40] = dataSize & 0xFF;
        header[41] = (dataSize >> 8) & 0xFF;
        header[42] = (dataSize >> 16) & 0xFF;
        header[43] = (dataSize >> 24) & 0xFF;

        file.write(reinterpret_cast<const char *>(header), 44);
        file.write(pcmData);
        file.close();
    }
};

class MousePressEventFilter2 : public QObject {
    Q_OBJECT
  public:
    MousePressEventFilter2(AudioController* controller,
                           QObject* parent = nullptr)
        : QObject(parent), m_controller(controller) {}

  protected:
    bool eventFilter(QObject* obj, QEvent* event) override {
        if (event->type() == QEvent::MouseButtonPress) {
            m_controller->triggerClick();
        }
        return QObject::eventFilter(obj, event);
    }

  private:
    AudioController* m_controller;
};

int main(int argc, char* argv[]) {
    // Force basic render loop. On Linux systems with fallback/software drivers
    // (MESA/ZINK/EGL warnings), the default "threaded" render loop aggressively
    // starves the CPU/GPU bus, causing audio stuttering/breaking that magically
    // disappears when the window is minimized (since minimizing stops rendering).
    // This forces single-threaded, cooperative rendering.
    qputenv("QSG_RENDER_LOOP", "basic");

    // Slightly increase PulseAudio buffer latency to prevent buffer under-runs
    // when the CPU is under load from the QML scene graph.
    qputenv("PULSE_LATENCY_MSEC", "60");

    QGuiApplication app(argc, argv);

    AudioController* audioCtrl = new AudioController(&app);
    MousePressEventFilter2* clickFilter =
        new MousePressEventFilter2(audioCtrl, &app);
    app.installEventFilter(clickFilter);

    QQmlApplicationEngine engine;
    qmlRegisterUncreatableMetaObject(MankalaEngineWrappers::staticMetaObject,
                                     "Mankala", 1, 0, "Enums", "Only enums");
    // qmlRegisterType<Game>("Game", 1, 0, "Game");
    // qmlRegisterType<Game>("Game", 1, 0, "Game");
    Game* game = new Game(); // dynamic allocation
    engine.rootContext()->setContextProperty("game", game);
#ifdef HAVE_QXMPP
    // qmlRegisterType<EstablishXMPP>("XMPP", 1, 0, "XMPP");
    EstablishXMPP* xmpp = new EstablishXMPP();
    engine.rootContext()->setContextProperty("xmpp", xmpp);
    QObject::connect(xmpp, &EstablishXMPP::gameMoveReceived, game,
                     &Game::applyXmppMove);
    QObject::connect(xmpp, &EstablishXMPP::gameMoveSent, game,
                     &Game::applyXmppMove);
#endif
    engine.addImportPath(QString::fromStdString("%0/../components")
                             .arg(QGuiApplication::applicationDirPath()));
    QObject::connect(
        &engine, &QQmlApplicationEngine::objectCreationFailed, &app,
        []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.loadFromModule("app", "Main");
    return app.exec();
}

#include "main.moc"
