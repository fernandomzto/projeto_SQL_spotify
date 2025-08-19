-- Entendendo de onde está vindo o erro
-- Ao tentar utilizar o código abaixo para popular a tabela dim_albuns, encontrei erro de chaves primárias duplicadas
INSERT INTO dim_albuns (track_album_id, track_album_name, track_album_release_date, fk_artista)
SELECT DISTINCT s.track_album_id, s.track_album_name, s.track_album_release_date, a.id_artista 
FROM spotify_staging s
JOIN dim_artistas a ON s.track_artist = a.nome_artista;

-- O que acontece é o que o mesmo track_album_id está relacionado a diversos artistas, então a relação entre as tabelas precisa mudar
-- Um album pode ter vários artistas e um artista pode ter vários albuns

-- Abaixo está um código para verificar onde estava o problema:
-- Definir @album = '0U28P0QVB1QRxpqp5IHOlH' que no caso é o track_album_id que estava ocorrendo o problema
SET @album := '0U28P0QVB1QRxpqp5IHOlH';

-- Contar quantas ocorrências desse mesmo track_album_id está aparecendo
SELECT COUNT(*) AS linhas
FROM spotify_staging
WHERE track_album_id = @album;

-- Verificando qual a causa do erro: se são artistas, nomes do album ou datas que são distintas
SELECT
  COUNT(DISTINCT TRIM(track_artist))            AS artistas_distintos,
  COUNT(DISTINCT TRIM(track_album_name))        AS nomes_distintos,
  COUNT(DISTINCT track_album_release_date)      AS datas_distintas
FROM spotify_staging
WHERE track_album_id = @album;

-- Após identicar que o problema está em artitas_distintos, busquei saber quais eram esses artistas
SELECT DISTINCT TRIM(track_artist) AS track_artist
FROM spotify_staging
WHERE track_album_id = @album
ORDER BY 1;

-- Uma vez identificado o problema, quero saber se isso pode estar ocorrendo para outros albuns e artistas
SELECT
  track_album_id,
  COUNT(DISTINCT TRIM(track_artist)) AS artistas_distintos
FROM spotify_staging
GROUP BY track_album_id
HAVING artistas_distintos > 1
ORDER BY artistas_distintos DESC;