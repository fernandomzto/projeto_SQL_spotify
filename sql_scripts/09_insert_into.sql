-- Populando as tabelas finais

-- Populando dim_artistas
INSERT INTO dim_artistas (nome_artista)
SELECT DISTINCT track_artist
FROM spotify_staging
WHERE track_artist IS NOT NULL;

-- Populando corretamente dim_albuns após resolução do erro (ver script solucao_dim_albuns)

-- Usamos INSERT IGNORE para evitar erros caso o mesmo track_album_id apareça com nomes ou datas ligeiramente diferentes.
-- Ele insere a primeira ocorrência que encontra e ignora as subsequentes para o mesmo ID.
INSERT IGNORE INTO dim_albuns (track_album_id, track_album_name, track_album_release_date)
SELECT DISTINCT
    track_album_id,
    track_album_name,
    track_album_release_date
FROM
    spotify_staging
WHERE
    track_album_id IS NOT NULL;
    
-- Populando f_albuns_artistas
INSERT INTO f_albuns_artistas (fk_album, fk_artista)
SELECT DISTINCT
    s.track_album_id,
    a.id_artista
FROM
    spotify_staging s
JOIN
    dim_artistas a ON s.track_artist = a.nome_artista
WHERE
    s.track_album_id IS NOT NULL;
    
-- Populando dim_faixas
INSERT INTO dim_faixas (track_id, track_name, fk_album)
SELECT DISTINCT
    s.track_id,
    s.track_name,
    al.track_album_id
FROM spotify_staging s
JOIN dim_albuns al ON s.track_album_id = al.track_album_id;

-- Inserindo característica em f_caracteristicas_faixa
INSERT INTO f_caracteristicas_faixa (
    fk_track, track_popularity, duration_ms, energy, tempo,
    danceability, loudness, valence, speechiness, instrumentalness, acousticness
)
SELECT DISTINCT
    s.track_id, s.track_popularity, s.duration_ms, s.energy, s.tempo,
    s.danceability, s.loudness, s.valence, s.speechiness, s.instrumentalness, s.acousticness
FROM spotify_staging s;

-- Populando dim_playlists
-- Nesse caso usei MIN para pegar apenas o primeiro nome em ordem alfabética pois estava acontecendo um erro semelhanto ao do dim_albuns
-- Mas aqui o problema é que, para um mesmo playlist_id haviam dois nomes diferentes em playlist_name (por exemplo: Death Metal Essentials e Metal Essentials)
INSERT INTO dim_playlists (id_playlist, nome_playlist, genero_playlist)
SELECT
    playlist_id,
    MIN(playlist_name) AS nome_playlist, -- Pega o primeiro nome em ordem alfabética
    MIN(playlist_genre) AS genero_playlist -- O gênero provavelmente é o mesmo, mas usamos MIN para consistência
FROM
    spotify_staging
WHERE
    playlist_id IS NOT NULL
GROUP BY
    playlist_id;
 
-- Inserindo Relacionamento Faixa - Playlist
INSERT INTO f_faixas_playlists (fk_track, fk_playlist)
SELECT DISTINCT track_id, playlist_id
FROM spotify_staging;













