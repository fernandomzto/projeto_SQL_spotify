-- Carregando dados do arquivo fonte para a tabela temporária

LOAD DATA LOCAL INFILE 'D:/Dados/spotify/high_popularity_spotify_data.csv'
INTO TABLE spotify_staging
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"' 
ESCAPED BY '\\'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(energy, tempo, danceability, playlist_genre, loudness, liveness, valence, track_artist,
time_signature, speechiness, track_popularity, track_href, uri, track_album_name, playlist_name,
analysis_url, track_id, track_name, track_album_release_date, instrumentalness, track_album_id,
modo, chave, duration_ms, acousticness, id, playlist_subgenre, tipo, playlist_id)
;