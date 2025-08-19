-- Verificando o erro de duplicadatas ao tentar popular dim_playlists usando o código:
INSERT INTO dim_playlists (id_playlist, nome_playlist, genero_playlist)
SELECT DISTINCT
    playlist_id, playlist_name, playlist_genre
FROM spotify_staging;

-- Verificação do erro
SET @playlist := '37i9dQZF1DWWOaP4H0w5b0';

-- Quantos registros estão aparecendo para esse playlist_id?
SELECT COUNT(*) AS linhas
FROM spotify_staging
WHERE playlist_id = @playlist;

-- Onde está o erro? Mesmo nome da playlist? Mesmo gênero?
SELECT
  COUNT(DISTINCT TRIM(playlist_name))            AS playlist_distintas,
  COUNT(DISTINCT TRIM(playlist_genre))        AS generos_distintos
FROM spotify_staging
WHERE playlist_id = @playlist;

-- Identificado que o erro está no nome das playlists, quais são os nomes que estão aparecendo?
SELECT DISTINCT TRIM(playlist_name) AS playlist_name
FROM spotify_staging
WHERE playlist_id = @playlist
ORDER BY 1;

-- Verificar se isso está ocorrendo para outros playlist_id
SELECT
  playlist_id,
  COUNT(DISTINCT TRIM(playlist_name)) AS playlist_names_distintos
FROM spotify_staging
GROUP BY playlist_id
HAVING playlist_names_distintos > 1
ORDER BY playlist_names_distintos DESC;