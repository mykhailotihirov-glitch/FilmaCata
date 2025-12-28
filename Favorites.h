#ifndef FAVORITES_H
#define FAVORITES_H

#include <QObject>
#include <QVariant>

class Favorites : public QObject {
    Q_OBJECT
public:
    explicit Favorites(QObject *parent = nullptr);

    Q_INVOKABLE void initDatabase();

    // Додати у вибране
    Q_INVOKABLE void addFavorite(int id,
                                const QString &type,
                                const QString &title,
                                const QString &poster,
                                double rating,
                                const QString &description,
                                const QString &backdrop,
                                const QString &trailer);

    // Видалити зі списку
    Q_INVOKABLE void removeFavorite(int id);
    // Перевірка — чи є в вибраному
    Q_INVOKABLE bool isFavorite(int id);
    // Зміна статусу
    Q_INVOKABLE void updateStatus(int id, const QString &newStatus);
    Q_INVOKABLE QVariantList loadFavorites(const QString &typeFilter = QString());
    Q_INVOKABLE void updateCurrentEpisode(int id, int episode);
    Q_INVOKABLE void updateCurrentSeason(int id, int season);

signals:
    void favoritesChanged();
};

#endif // FAVORITES_H
