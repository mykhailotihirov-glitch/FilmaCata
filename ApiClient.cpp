#include "ApiClient.h"
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QSqlError>
#include <QFile>
#include <QDebug>

ApiClient::ApiClient(QObject *parent) : QObject(parent) {}

// Пошук фільмів
void ApiClient::searchMovie(const QString &title) {
    QUrl url("https://api.themoviedb.org/3/search/movie");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    query.addQueryItem("query", title);
    url.setQuery(query);

    QNetworkRequest request(url);
    QNetworkReply *reply = manager.get(request);

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        if (results.isEmpty()) {
            qDebug() << "Нічого не знайдено.";
            return;
        }

        QJsonObject movie = results.first().toObject();
        int id = movie["id"].toInt();
        QString name = movie["title"].toString();
        QString desc = movie["overview"].toString();
        QString posterUrl = "https://image.tmdb.org/t/p/w500" + movie["poster_path"].toString();
        QString backdropUrl = "https://image.tmdb.org/t/p/w780" + movie["backdrop_path"].toString();
        QString releaseDate = movie["release_date"].toString();
        double rating = movie["vote_average"].toDouble();
        int votes = movie["vote_count"].toInt();

        QVariantList genresList;
        for (auto g : movie["genre_ids"].toArray()) {
            genresList.append(g.toInt());
        }

        emit movieFound(id, name, desc, posterUrl, releaseDate, rating, votes, backdropUrl, genresList);
    });
}

// Фільми
void ApiClient::getPopularMovies() {
    QUrl url("https://api.themoviedb.org/3/movie/popular");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        if (reply->error() != QNetworkReply::NoError) {
            qDebug() << "Network Error:" << reply->errorString();
            emit connectionError();
            reply->deleteLater();
            return;
        }
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList movies;
        for (auto value : std::as_const(results)) {
            QJsonObject obj = value.toObject();
            QVariantMap item;
            item["title"] = obj["title"].toString();
            item["poster"] = "https://image.tmdb.org/t/p/w300" + obj["poster_path"].toString();
            item["rating"] = obj["vote_average"].toDouble();
            movies.append(item);
        }

        emit popularMoviesLoaded(movies);
    });
}

void ApiClient::getTopRatedMovies() {
    QUrl url("https://api.themoviedb.org/3/movie/top_rated");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        if (reply->error() != QNetworkReply::NoError) {
            qDebug() << "Network Error:" << reply->errorString();
            emit connectionError();
            reply->deleteLater();
            return;
        }
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList movies;
        for (auto value : std::as_const(results)) {
            QJsonObject obj = value.toObject();
            QVariantMap item;
            item["title"] = obj["title"].toString();
            item["poster"] = "https://image.tmdb.org/t/p/w300" + obj["poster_path"].toString();
            item["rating"] = obj["vote_average"].toDouble();
            movies.append(item);
        }

        emit topRatedMoviesLoaded(movies);
    });
}

void ApiClient::getNowPlayingMovies() {
    QUrl url("https://api.themoviedb.org/3/movie/now_playing");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        if (reply->error() != QNetworkReply::NoError) {
            qDebug() << "Network Error:" << reply->errorString();
            emit connectionError();
            reply->deleteLater();
            return;
        }
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList movies;
        for (auto value : std::as_const(results)) {
            QJsonObject obj = value.toObject();
            QVariantMap item;
            item["title"] = obj["title"].toString();
            item["poster"] = "https://image.tmdb.org/t/p/w300" + obj["poster_path"].toString();
            item["rating"] = obj["vote_average"].toDouble();
            movies.append(item);
        }

        emit nowPlayingMoviesLoaded(movies);
    });
}


// Пошук серіалів
void ApiClient::searchSeries(const QString &title) {
    QUrl url("https://api.themoviedb.org/3/search/tv");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    query.addQueryItem("query", title);
    url.setQuery(query);

    QNetworkRequest request(url);
    QNetworkReply *reply = manager.get(request);

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        if (results.isEmpty()) {
            qDebug() << "Нічого не знайдено для серіалу:" << title;
            return;
        }

        QJsonObject series = results.first().toObject();
        int seriesId = series["id"].toInt();
        QString name = series["name"].toString();
        QString desc = series["overview"].toString();
        QString posterPath = series["poster_path"].toString();
        QString backdropPath = series["backdrop_path"].toString();
        QString posterUrl = "https://image.tmdb.org/t/p/w500" + posterPath;
        QString backdropUrl = "https://image.tmdb.org/t/p/w780" + backdropPath;
        QString releaseDate = series["first_air_date"].toString();
        double rating = series["vote_average"].toDouble();
        int votes = series["vote_count"].toInt();
        QVariantList genresList;
        for (auto g : series["genre_ids"].toArray()) {
            genresList.append(g.toInt());
        }

        emit seriesFound(seriesId, name, desc, posterUrl, releaseDate, rating, votes, backdropUrl, genresList);
    });
}

// Серіали
void ApiClient::getPopularSeries() {
    QUrl url("https://api.themoviedb.org/3/tv/popular");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        if (reply->error() != QNetworkReply::NoError) {
            qDebug() << "Network Error:" << reply->errorString();
            emit connectionError();
            reply->deleteLater();
            return;
        }
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList series;
        for (auto value : std::as_const(results)) {
            QJsonObject obj = value.toObject();
            QVariantMap item;
            item["title"] = obj["name"].toString();
            item["poster"] = "https://image.tmdb.org/t/p/w300" + obj["poster_path"].toString();
            item["rating"] = obj["vote_average"].toDouble();
            series.append(item);
        }

        emit popularSeriesLoaded(series);
    });
}

void ApiClient::getTopRatedSeries() {
    QUrl url("https://api.themoviedb.org/3/tv/top_rated");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        if (reply->error() != QNetworkReply::NoError) {
            qDebug() << "Network Error:" << reply->errorString();
            emit connectionError();
            reply->deleteLater();
            return;
        }
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList series;
        for (auto value : std::as_const(results)) {
            QJsonObject obj = value.toObject();
            QVariantMap item;
            item["title"] = obj["name"].toString();
            item["poster"] = "https://image.tmdb.org/t/p/w300" + obj["poster_path"].toString();
            item["rating"] = obj["vote_average"].toDouble();
            series.append(item);
        }

        emit topRatedSeriesLoaded(series);
    });
}

void ApiClient::getAiringTodaySeries() {
    QUrl url("https://api.themoviedb.org/3/tv/airing_today");
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        if (reply->error() != QNetworkReply::NoError) {
            qDebug() << "Network Error:" << reply->errorString();
            emit connectionError();
            reply->deleteLater();
            return;
        }
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList series;
        for (auto value : std::as_const(results)) {
            QJsonObject obj = value.toObject();
            QVariantMap item;
            item["title"] = obj["name"].toString();
            item["poster"] = "https://image.tmdb.org/t/p/w300" + obj["poster_path"].toString();
            item["rating"] = obj["vote_average"].toDouble();
            series.append(item);
        }

        emit airingTodaySeriesLoaded(series);
    });
}

// трейлери
void ApiClient::getMovieTrailer(int movieId) {
    auto tryFetch = [=](const QString &lang) {
        QUrl url(QString("https://api.themoviedb.org/3/movie/%1/videos").arg(movieId));
        QUrlQuery query;
        query.addQueryItem("api_key", API_KEY);
        query.addQueryItem("language", lang);
        url.setQuery(query);

        QNetworkRequest request(url);
        QNetworkReply *reply = manager.get(request);

        connect(reply, &QNetworkReply::finished, [=]() {
            QByteArray data = reply->readAll();
            reply->deleteLater();

            QJsonDocument doc = QJsonDocument::fromJson(data);
            QJsonArray results = doc["results"].toArray();

            QString trailerUrl;
            for (auto v : std::as_const(results)) {
                QJsonObject obj = v.toObject();
                if (obj["site"].toString() == "YouTube" &&
                    (obj["type"].toString().contains("Trailer") ||
                     obj["type"].toString().contains("Teaser"))) {

                    trailerUrl = "https://www.youtube.com/watch?v=" + obj["key"].toString();
                    break;
                }
            }

            if (!trailerUrl.isEmpty()) {
                emit trailerLoaded(trailerUrl);
            } else if (lang == "uk-UA") {
                // fallback → англійська
                getMovieTrailerEN(movieId);
            } else {
                // взагалі немає
                emit trailerLoaded("");
            }
        });
    };

    tryFetch("uk-UA");
}

void ApiClient::getMovieTrailerEN(int movieId) {
    QUrl url(QString("https://api.themoviedb.org/3/movie/%1/videos").arg(movieId));
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "en-US");
    url.setQuery(query);

    QNetworkRequest request(url);
    QNetworkReply *reply = manager.get(request);

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QString trailerUrl;
        for (auto v : std::as_const(results)) {
            QJsonObject obj = v.toObject();

            if (obj["site"].toString() == "YouTube" &&
                (obj["type"].toString().contains("Trailer") ||
                 obj["type"].toString().contains("Teaser"))) {

                trailerUrl = "https://www.youtube.com/watch?v=" + obj["key"].toString();
                break;
            }
        }

        emit trailerLoaded(trailerUrl);
    });
}

void ApiClient::getSeriesTrailer(int seriesId) {
    auto tryFetch = [=](const QString &lang) {
        QUrl url(QString("https://api.themoviedb.org/3/tv/%1/videos").arg(seriesId));
        QUrlQuery query;
        query.addQueryItem("api_key", API_KEY);
        query.addQueryItem("language", lang);
        url.setQuery(query);

        QNetworkRequest request(url);
        QNetworkReply *reply = manager.get(request);

        connect(reply, &QNetworkReply::finished, [=]() {
            QByteArray data = reply->readAll();
            reply->deleteLater();

            QJsonDocument doc = QJsonDocument::fromJson(data);
            QJsonArray results = doc["results"].toArray();

            QString trailerUrl;
            for (auto v : std::as_const(results)) {
                QJsonObject obj = v.toObject();
                if (obj["site"].toString() == "YouTube" &&
                    (obj["type"].toString().contains("Trailer") || obj["type"].toString().contains("Teaser"))) {
                    trailerUrl = "https://www.youtube.com/watch?v=" + obj["key"].toString();
                    break;
                }
            }

            if (!trailerUrl.isEmpty()) {
                emit seriesTrailerLoaded(trailerUrl);
            } else if (lang == "uk-UA") {
                getSeriesTrailerEN(seriesId);
            } else {
                emit seriesTrailerLoaded("");
            }
        });
    };

    tryFetch("uk-UA");
}

void ApiClient::getSeriesTrailerEN(int seriesId) {
    QUrl url(QString("https://api.themoviedb.org/3/tv/%1/videos").arg(seriesId));
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "en-US");
    url.setQuery(query);

    QNetworkRequest request(url);
    QNetworkReply *reply = manager.get(request);

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QString trailerUrl;
        for (auto v : std::as_const(results)) {
            QJsonObject obj = v.toObject();
            if (obj["site"].toString() == "YouTube" &&
                (obj["type"].toString().contains("Trailer") || obj["type"].toString().contains("Teaser"))) {
                trailerUrl = "https://www.youtube.com/watch?v=" + obj["key"].toString();
                break;
            }
        }

        emit seriesTrailerLoaded(trailerUrl);
    });
}
// Сезони
void ApiClient::getSeriesSeasons(int seriesId)
{
    QUrl url(QString("https://api.themoviedb.org/3/tv/%1").arg(seriesId));
    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonObject obj = QJsonDocument::fromJson(data).object();
        QJsonArray arr = obj["seasons"].toArray();

        QVariantList list;
        for (auto v : std::as_const(arr)) {
            QJsonObject s = v.toObject();
            QVariantMap m;
            m["name"] = s["name"].toString();
            m["season_number"] = s["season_number"].toInt();
            list.append(m);
        }

        emit seasonsLoaded(list);
    });
}
// Серії
void ApiClient::getSeasonEpisodes(int seriesId, int seasonNumber)
{
    QUrl url(QString("https://api.themoviedb.org/3/tv/%1/season/%2")
                 .arg(seriesId)
                 .arg(seasonNumber));

    QUrlQuery query;
    query.addQueryItem("api_key", API_KEY);
    query.addQueryItem("language", "uk-UA");
    url.setQuery(query);

    QNetworkReply *reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonObject obj = QJsonDocument::fromJson(data).object();
        QJsonArray arr = obj["episodes"].toArray();

        QVariantList list;
        for (auto v : std::as_const(arr)) {
            QJsonObject e = v.toObject();
            QVariantMap m;
            m["name"] = e["name"].toString();
            m["episode_number"] = e["episode_number"].toInt();
            list.append(m);
        }

        emit episodesLoaded(list);
    });
}

// Жанри
void ApiClient::getMovieGenres()
{
    QUrl url("https://api.themoviedb.org/3/genre/movie/list");
    QUrlQuery q;
    q.addQueryItem("api_key", API_KEY);
    q.addQueryItem("language", "uk-UA");
    url.setQuery(q);

    QNetworkRequest req(url);
    auto *reply = manager.get(req);

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray arr = doc["genres"].toArray();

        QVariantMap genres;

        for (auto v : std::as_const(arr)) {
            QJsonObject obj = v.toObject();
            int id = obj["id"].toInt();
            QString name = obj["name"].toString();

            genres[QString::number(id)] = name;
        }

        emit movieGenresLoaded(genres);
    });
}


void ApiClient::getSeriesGenres()
{
    QUrl url("https://api.themoviedb.org/3/genre/tv/list");
    QUrlQuery q;
    q.addQueryItem("api_key", API_KEY);
    q.addQueryItem("language", "uk-UA");
    url.setQuery(q);

    QNetworkRequest req(url);
    auto *reply = manager.get(req);

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray arr = doc["genres"].toArray();

        QVariantMap genres;

        for (auto v : std::as_const(arr)) {
            QJsonObject obj = v.toObject();
            int id = obj["id"].toInt();
            QString name = obj["name"].toString();

            genres[QString::number(id)] = name;
        }

        emit seriesGenresLoaded(genres);

    });
}

void ApiClient::searchSeriesSuggestions(const QString &query)
{
    if (query.isEmpty()) {
        emit seriesSuggestionsLoaded({});
        return;
    }

    QUrl url("https://api.themoviedb.org/3/search/tv");
    QUrlQuery q;
    q.addQueryItem("api_key", API_KEY);
    q.addQueryItem("language", "uk-UA");
    q.addQueryItem("query", query);
    url.setQuery(q);

    QNetworkReply* reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList list;
        for (auto v : std::as_const(results)) {
            QJsonObject o = v.toObject();
            QVariantMap m;
            m["id"] = o["id"].toInt();
            m["name"] = o["name"].toString();
            m["poster"] = "https://image.tmdb.org/t/p/w185" + o["poster_path"].toString();
            list.append(m);
        }

        emit seriesSuggestionsLoaded(list);
    });
}

void ApiClient::searchMovieSuggestions(const QString &query)
{
    if (query.isEmpty()) {
        emit moviesSuggestionsLoaded({});
        return;
    }

    QUrl url("https://api.themoviedb.org/3/search/movie");
    QUrlQuery q;
    q.addQueryItem("api_key", API_KEY);
    q.addQueryItem("language", "uk-UA");
    q.addQueryItem("query", query);
    url.setQuery(q);

    QNetworkReply* reply = manager.get(QNetworkRequest(url));

    connect(reply, &QNetworkReply::finished, [=]() {
        QByteArray data = reply->readAll();
        reply->deleteLater();

        QJsonDocument doc = QJsonDocument::fromJson(data);
        QJsonArray results = doc["results"].toArray();

        QVariantList list;
        for (auto v : std::as_const(results)) {
            QJsonObject o = v.toObject();
            QVariantMap m;
            m["id"] = o["id"].toInt();
            m["title"] = o["title"].toString();
            m["poster"] = "https://image.tmdb.org/t/p/w185" + o["poster_path"].toString();
            list.append(m);
        }

        emit moviesSuggestionsLoaded(list);
    });
}
