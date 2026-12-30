#pragma once

#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkProxy>
#include <QNetworkRequest>
#include <QRegularExpression>
#include <QVariantList>
#include <algorithm>

class SecurityLabBackend : public QObject {
    Q_OBJECT
    QNetworkAccessManager network;

public:
    explicit SecurityLabBackend(QObject *parent = nullptr) : QObject(parent) {
        network.setProxy(QNetworkProxy::NoProxy);
    }

    Q_INVOKABLE QVariantList processSnapshot() const {
        QVariantList processes;
        const QStringList entries = QDir("/proc").entryList(QDir::Dirs | QDir::NoDotAndDotDot);
        for (const QString &entry : entries) {
            bool numeric = false;
            const int pid = entry.toInt(&numeric);
            if (!numeric || pid < 1)
                continue;

            QFile stat("/proc/" + entry + "/stat");
            if (!stat.open(QIODevice::ReadOnly))
                continue;

            // Linux places the process name inside parentheses. The name itself can contain ')'.
            const QByteArray record = stat.read(4096);
            const auto first = record.indexOf('(');
            const auto last = record.lastIndexOf(')');
            if (first < 0 || last <= first)
                continue;
            const auto fields = record.mid(last + 1).simplified().split(' ');
            if (fields.size() <= 19)
                continue;
            bool parentOk = false;
            const int parent = fields[1].toInt(&parentOk);
            bool startOk = false;
            const auto startTicks = fields[19].toULongLong(&startOk);
            if (!parentOk || !startOk)
                continue;

            QString name = QString::fromUtf8(record.mid(first + 1, last - first - 1));
            name.replace(QRegularExpression("[\\p{Cc}\\p{Cf}]"), "?");
            processes.append(QVariantMap{
                {"pid", pid}, {"parent", parent}, {"name", name},
                {"state", QString::fromLatin1(fields[0])},
                {"started", QString::number(startTicks)}
            });
        }
        std::sort(processes.begin(), processes.end(), [](const QVariant &left, const QVariant &right) {
            return left.toMap().value("pid").toInt() < right.toMap().value("pid").toInt();
        });
        return processes;
    }

    Q_INVOKABLE bool askModel(const QString &model, const QString &question) {
        static const QRegularExpression localModel("^[A-Za-z0-9_.:/-]{1,128}$");
        if (!localModel.match(model).hasMatch() || model.endsWith("-cloud", Qt::CaseInsensitive)
            || model.endsWith(":cloud", Qt::CaseInsensitive) || question.trimmed().isEmpty())
            return false;

        QNetworkRequest request(QUrl("http://127.0.0.1:11434/api/generate"));
        request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
        request.setTransferTimeout(30000);
        request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::ManualRedirectPolicy);
        request.setAttribute(QNetworkRequest::AutoDeleteReplyOnFinishAttribute, true);
        const QJsonObject body{
            {"model", model},
            {"system", "Classify the question. Output only logins (authentication or failed attempts), "
                       "link (who launched a process or whether records are linked), "
                       "limits (missing evidence or uncertainty), or unknown. Never answer the question."},
            {"prompt", question.left(300)}, {"stream", false},
            {"options", QJsonObject{{"temperature", 0}, {"num_predict", 24}}}
        };
        QNetworkReply *reply = network.post(request, QJsonDocument(body).toJson(QJsonDocument::Compact));
        connect(reply, &QNetworkReply::finished, this, [this, reply] {
            if (reply->error() != QNetworkReply::NoError) {
                emit modelResult({}, "Ollama could not answer. Check that the local server and model are available.");
                return;
            }
            const auto response = QJsonDocument::fromJson(reply->readAll()).object();
            const QString route = response.value("response").toString().trimmed().toLower();
            if (route == "logins" || route == "link" || route == "limits" || route == "unknown")
                emit modelResult(route, {});
            else
                emit modelResult({}, "The model returned an unsupported answer. Choose one of the offline questions.");
        });
        return true;
    }

signals:
    void modelResult(const QString &route, const QString &error);
};
