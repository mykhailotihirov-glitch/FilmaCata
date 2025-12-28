#ifndef APICLIENT_H
#define APICLIENT_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QUrlQuery>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QVariantList>

class ApiClient : public QObject
{
    Q_OBJECT
public:
    explicit ApiClient(QObject *parent = nullptr);
    // Фільми
    Q_INVOKABLE void searchMovie(const QString &title);
    Q_INVOKABLE void getPopularMovies();
    Q_INVOKABLE void getTopRatedMovies();
    Q_INVOKABLE void getNowPlayingMovies();

    // Серіали
    Q_INVOKABLE void searchSeries(const QString &title);
    Q_INVOKABLE void getPopularSeries();
    Q_INVOKABLE void getTopRatedSeries();
    Q_INVOKABLE void getAiringTodaySeries();

    // Трейлер
    Q_INVOKABLE void getMovieTrailer(int movieId);
    Q_INVOKABLE void getSeriesTrailer(int seriesId);
    void getSeriesTrailerEN(int seriesId);
    void getMovieTrailerEN(int movieId);

    // Сезон та серії
    Q_INVOKABLE void getSeriesSeasons(int seriesId);
    Q_INVOKABLE void getSeasonEpisodes(int seriesId, int seasonNumber);

    // Жанри
    Q_INVOKABLE void getMovieGenres();
    Q_INVOKABLE void getSeriesGenres();

    // Пошук
    Q_INVOKABLE void searchSeriesSuggestions(const QString &query);
    Q_INVOKABLE void searchMovieSuggestions(const QString &query);


signals:
    // Для фільмів
    void movieFound(int movieId, QString title, QString desc, QString posterUrl,
    QString releaseDate, double rating, int votes, QString backdropUrl, QVariantList genreList);
    void popularMoviesLoaded(QVariantList movies);
    void topRatedMoviesLoaded(QVariantList movies);
    void nowPlayingMoviesLoaded(QVariantList movies);

    // Для серіалів
    void seriesFound(int seriesId, QString title, QString desc, QString posterUrl,
    QString releaseDate, double rating, int votes, QString backdropUrl, QVariantList genreList);
    void popularSeriesLoaded(QVariantList series);
    void topRatedSeriesLoaded(QVariantList series);
    void airingTodaySeriesLoaded(QVariantList series);

    // Трейлер
    void trailerLoaded(QString url);
    void seriesTrailerLoaded(QString url);

    // Сезон та серії
    void seasonsLoaded(QVariantList seasons);
    void episodesLoaded(QVariantList episodes);

    // Жанри
    void movieGenresLoaded(QVariantMap genres);
    void seriesGenresLoaded(QVariantMap genres);

    // Пошук
    void seriesSuggestionsLoaded(QVariantList suggestions);
    void moviesSuggestionsLoaded(QVariantList suggestions);
    // Перевірка підключення серверу
    void connectionError();
private:
    QNetworkAccessManager manager;
    const QString API_KEY = "f50f8260125de94ea8f0ddac0d4b8054";
};

#endif // APICLIENT_H
