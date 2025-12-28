#include "Favorites.h"
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QVariantMap>
#include <QDebug>
#include <qjsonarray.h>

Favorites::Favorites(QObject *parent)
    : QObject(parent)
{
}

void Favorites::initDatabase()
{
    QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName("favorites.db");

    if (!db.open()) {
        qDebug() << "DB open:" << db.lastError().text();
        return;
    }

    QSqlQuery q;
    const char *ddl =
        "CREATE TABLE IF NOT EXISTS favorites ("
        "  id INTEGER PRIMARY KEY,"
        "  type TEXT,"
        "  title TEXT,"
        "  poster TEXT,"
        "  rating REAL,"
        "  status TEXT,"
        "  description TEXT,"
        "  backdrop TEXT,"
        "  trailer TEXT,"
        "  current_season INTEGER DEFAULT 1,"
        "  current_episode INTEGER DEFAULT 0"
        ");";

    if (!q.exec(ddl)) {
        qDebug() << "DDL:" << q.lastError().text();
    }
    QSqlQuery check;
    check.exec("PRAGMA table_info(favorites)");
    bool hasSeason = false;
    bool hasEpisode = false;

    while (check.next()) {
        QString col = check.value(1).toString();
        if (col == "current_season") hasSeason = true;
        if (col == "current_episode") hasEpisode = true;
    }

    // Додати, якщо немає
    if (!hasSeason) {
        QSqlQuery alter;
        alter.exec("ALTER TABLE favorites ADD COLUMN current_season INTEGER DEFAULT 1");
    }

    if (!hasEpisode) {
        QSqlQuery alter;
        alter.exec("ALTER TABLE favorites ADD COLUMN current_episode INTEGER DEFAULT 0");
    }

}

void Favorites::addFavorite(int id,
                            const QString &type,
                            const QString &title,
                            const QString &poster,
                            double rating,
                            const QString &description,
                            const QString &backdrop,
                            const QString &trailer)
{
    QSqlDatabase db = QSqlDatabase::database();
    if (!db.isOpen() && !db.open()) {
        qDebug() << " DB not open in addFavorite";
        return;
    }

    if (isFavorite(id)) {
        qDebug() << " already exists";
        emit favoritesChanged();
        return;
    }

    QSqlQuery q;
    q.prepare(
        "INSERT INTO favorites("
        " id, type, title, poster, rating, status, description, backdrop, trailer, current_season, current_episode"
        ") VALUES(?,?,?,?,?,?,?,?,?,?,?)"
        );
    q.addBindValue(id);
    q.addBindValue(type);
    q.addBindValue(title);
    q.addBindValue(poster);
    q.addBindValue(rating);
    q.addBindValue(QStringLiteral("планую подивитися"));
    q.addBindValue(description);
    q.addBindValue(backdrop);
    q.addBindValue(trailer);
    q.addBindValue(1);
    q.addBindValue(0);

    if (!q.exec()) {
        qDebug() << "insert:" << q.lastError().text();
    }

    emit favoritesChanged();
}

void Favorites::removeFavorite(int id)
{
    QSqlDatabase db = QSqlDatabase::database();
    if (!db.isOpen() && !db.open()) {
        qDebug() << "DB not open in removeFavorite";
        return;
    }

    QSqlQuery q;
    q.prepare("DELETE FROM favorites WHERE id=?");
    q.addBindValue(id);

    if (!q.exec()) {
        qDebug() << "delete:" << q.lastError().text();
    }

    emit favoritesChanged();
}

bool Favorites::isFavorite(int id)
{
    QSqlDatabase db = QSqlDatabase::database();
    if (!db.isOpen() && !db.open()) {
        qDebug() << "DB not open in isFavorite";
        return false;
    }

    QSqlQuery q;
    q.prepare("SELECT COUNT(1) FROM favorites WHERE id=?");
    q.addBindValue(id);

    if (!q.exec()) {
        qDebug() << "exists:" << q.lastError().text();
        return false;
    }

    return (q.next() && q.value(0).toInt() > 0);
}

void Favorites::updateStatus(int id, const QString &newStatus)
{
    QSqlDatabase db = QSqlDatabase::database();
    if (!db.isOpen() && !db.open()) {
        qDebug() << "DB not open in updateStatus";
        return;
    }

    QSqlQuery q;
    q.prepare("UPDATE favorites SET status=? WHERE id=?");
    q.addBindValue(newStatus);
    q.addBindValue(id);

    if (!q.exec()) {
        qDebug() << "update:" << q.lastError().text();
    }

    emit favoritesChanged();
}

QVariantList Favorites::loadFavorites(const QString &typeFilter) {
    QVariantList list;

    QSqlQuery q;
    if (typeFilter.isEmpty()) {
        q.prepare("SELECT * FROM favorites ORDER BY id DESC");
    } else {
        q.prepare("SELECT * FROM favorites WHERE type=? ORDER BY id DESC");
        q.addBindValue(typeFilter);
    }

    if (!q.exec()) return list;

    while (q.next()) {
        QVariantMap m;
        m["id"] = q.value("id");
        m["type"] = q.value("type");
        m["title"] = q.value("title");
        m["poster"] = q.value("poster");
        m["rating"] = q.value("rating");
        m["status"] = q.value("status");
        m["description"] = q.value("description");
        m["backdrop"] = q.value("backdrop");
        m["trailer"] = q.value("trailer");
        m["current_episode"] = q.value("current_episode");
        m["current_season"] = q.value("current_season");
        list.append(m);
    }

    return list;
}
void Favorites::updateCurrentEpisode(int id, int episode)
{
    QSqlDatabase db = QSqlDatabase::database();
    if (!db.isOpen() && !db.open()) {
        qDebug() << "DB not open in updateCurrentEpisode";
        return;
    }

    QSqlQuery q;
    q.prepare("UPDATE favorites SET current_episode = ? WHERE id = ?");
    q.addBindValue(episode);
    q.addBindValue(id);

    if (!q.exec()) {
        qDebug() << "updateCurrentEpisode:" << q.lastError().text();
    }

    emit favoritesChanged();
}
void Favorites::updateCurrentSeason(int id, int season)
{
    QSqlQuery q;
    q.prepare("UPDATE favorites SET current_season = ? WHERE id = ?");
    q.addBindValue(season);
    q.addBindValue(id);

    if (!q.exec()) {
        qDebug() << "updateCurrentSeason:" << q.lastError().text();
    }

    emit favoritesChanged();
}
