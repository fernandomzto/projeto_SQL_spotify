CREATE TABLE dim_artistas (
    id_artista INT AUTO_INCREMENT PRIMARY KEY,
    nome_artista VARCHAR(255) UNIQUE NOT NULL -- UNIQUE garante que não haverá artistas duplicados
);

CREATE TABLE dim_albuns (
    track_album_id VARCHAR(255) PRIMARY KEY,
    track_album_name VARCHAR(255),
    track_album_release_date DATE,
    fk_artista INT,
    FOREIGN KEY (fk_artista) REFERENCES dim_artistas(id_artista)
);

CREATE TABLE dim_faixas (
    track_id VARCHAR(255) PRIMARY KEY,
    track_name VARCHAR(255),
    fk_album VARCHAR(255),
    FOREIGN KEY (fk_album) REFERENCES dim_albuns(track_album_id)
);

CREATE TABLE f_caracteristicas_faixa (
    fk_track VARCHAR(255) PRIMARY KEY, -- Cada faixa tem um único conjunto de características
    track_popularity INTEGER,
    duration_ms INT,
    energy DECIMAL(10, 1),
    tempo DECIMAL(10, 1),
    danceability DECIMAL(10, 2),
    loudness DECIMAL(10, 3),
    valence DECIMAL(10, 2),
    speechiness DECIMAL(10, 2),
    instrumentalness DECIMAL(10, 2),
    acousticness DECIMAL(10, 2),
    FOREIGN KEY (fk_track) REFERENCES dim_faixas(track_id)
);

CREATE TABLE dim_playlists (
    id_playlist VARCHAR(255) PRIMARY KEY,
    nome_playlist VARCHAR(255),
    genero_playlist VARCHAR(255)
);

CREATE TABLE f_faixas_playlists (
    fk_track VARCHAR(255),
    fk_playlist VARCHAR(255),
    PRIMARY KEY (fk_track, fk_playlist), -- A chave primária composta garante a unicidade da combinação faixa-playlist.
    FOREIGN KEY (fk_track) REFERENCES dim_faixas(track_id),
    FOREIGN KEY (fk_playlist) REFERENCES dim_playlists(id_playlist)
);