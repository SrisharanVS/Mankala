/*
    SPDX-FileCopyrightText: 2025 J Shiva Shankar <jangamshiva2005@gmail.com>

    SPDX-License-Identifier: GPL-3.0-or-later
*/
#include "CredentialStore.h"
#include <QPromise>
#include <qt6keychain/keychain.h>

CredentialStore::CredentialStore(QObject* parent) : QObject(parent) {}

QFuture<void> CredentialStore::saveCredentials(const QString& jid,
                                               const QString& password) {
    auto promise = std::make_shared<QPromise<void>>();
    auto future = promise->future();

    auto job = new QKeychain::WritePasswordJob(serviceName(), this);
    job->setAutoDelete(true);
    job->setKey(keyName());

    job->setTextData(jid + "|" + password);

    connect(job, &QKeychain::Job::finished, this, [=]() {
        if (job->error()) {
            promise->setException(std::make_exception_ptr(
                std::runtime_error(job->errorString().toStdString())));
        } else {
            promise->finish();
        }
    });
    job->start();
    return future;
}

QFuture<CredentialData> CredentialStore::loadCredentials() {
    auto promise = std::make_shared<QPromise<CredentialData>>();
    auto future = promise->future();

    auto job = new QKeychain::ReadPasswordJob(serviceName(), this);
    job->setAutoDelete(true);
    job->setKey(keyName());

    connect(job, &QKeychain::Job::finished, this, [=]() {
        if (job->error()) {
            if (job->error() == QKeychain::EntryNotFound) {
                promise->addResult(CredentialData());
            } else {
                promise->setException(std::make_exception_ptr(
                    std::runtime_error(job->errorString().toStdString())));
            }
        } else {
            QStringList parts = job->textData().split("|");
            CredentialData data;
            if (parts.size() >= 2) {
                data.jid = parts[0];
                data.password = parts[1];
            }
            promise->addResult(data);
        }
        promise->finish();
    });

    job->start();
    return future;
}

QFuture<void> CredentialStore::clearCredentials() {
    auto promise = std::make_shared<QPromise<void>>();
    auto future = promise->future();

    auto job = new QKeychain::DeletePasswordJob(serviceName(), this);
    job->setAutoDelete(true);
    job->setKey(keyName());

    connect(job, &QKeychain::Job::finished, this, [=]() {
        if (job->error() && job->error() != QKeychain::EntryNotFound) {
            promise->setException(std::make_exception_ptr(
                std::runtime_error(job->errorString().toStdString())));
        } else {
            promise->finish();
        }
    });

    job->start();
    return future;
}
