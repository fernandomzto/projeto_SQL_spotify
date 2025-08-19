-- Verificando Total de Faixas, Total de Artistas, Total de Albuns e Total de Playlists da nossa base
SELECT COUNT(*) AS TotalFaixas FROM dim_faixas;
SELECT COUNT(*) AS TotalArtistas FROM dim_artistas;
SELECT COUNT(*) AS TotalAlbuns FROM dim_albuns;
SELECT COUNT(*) AS TotalPlaylists FROM dim_playlists;


-- Verificando quais artistas possuem o maior número de faixas na nossa base.
SELECT
    t1.nome_artista,
    COUNT(t3.track_id) AS numero_de_faixas
FROM dim_artistas AS t1
JOIN f_albuns_artistas AS t2 ON t1.id_artista = t2.fk_artista
JOIN dim_faixas AS t3 ON t2.fk_album = t3.fk_album
GROUP BY t1.nome_artista
ORDER BY numero_de_faixas DESC
LIMIT 10;

-- O problema é que os artistas que fazem um feat/collab aparecerão diversas vezes. Por exemplo, o artista Bad_Bunny sozinho possui 34 faixas, mas em um feat com JHAYCO o Bad_Bunny aparece mais 20 vezes
-- Em um feat com The Marias, Bad_Bunny aparece mais 15 vezes e assim por diante.
-- Minha ideia original era definir um artista principal para verificar quantas faixas ele possui, independente de estar sozinho ou em colaboração.

-- Aqui tive que recorrer a ferramente de inteligência artificial para buscar uma solução
-- Foi sugerido que eu criasse uma CTE, uma 'tabela temporária' para definir os artistas principais.
-- Usamos uma Common Table Expression (CTE) para primeiro definir quem são os 'artistas principais'
WITH artistas_principais AS (
    -- Consideramos um artista principal aquele cujo nome não contém uma vírgula de colaboração
    SELECT nome_artista
    FROM dim_artistas
    WHERE nome_artista NOT LIKE '%,%'
)
SELECT
    t1.nome_artista AS artista_principal,
    -- Usamos COUNT(DISTINCT t4.track_id) para não contar a mesma faixa duas vezes
    -- caso um feat tenha dois artistas principais (ex: 'Shakira, Rihanna')
    COUNT(DISTINCT t4.track_id) AS numero_total_de_faixas
FROM
    artistas_principais AS t1
-- O passo chave: Juntamos a lista de artistas principais (t1) com a tabela de artistas completa (t2)
-- A condição é que o nome completo do artista (t2.nome_artista) contenha o nome do artista principal (t1.nome_artista)
JOIN
    dim_artistas AS t2 ON t2.nome_artista LIKE CONCAT('%', t1.nome_artista, '%')
-- A partir daqui, as junções são as mesmas que você já estava usando
JOIN
    f_albuns_artistas AS t3 ON t2.id_artista = t3.fk_artista
JOIN
    dim_faixas AS t4 ON t3.fk_album = t4.fk_album
GROUP BY
    t1.nome_artista
ORDER BY
    numero_total_de_faixas DESC
LIMIT 10;

-- Qual é a "assinatura de áudio" de cada gênero de playlist?
SELECT
    t1.genero_playlist,
    AVG(t3.danceability) AS MediaDancabilidade,
    AVG(t3.energy) AS MediaEnergia,
    AVG(t3.loudness) AS MediaVolume,
    AVG(t3.tempo) AS MediaTempo
FROM dim_playlists AS t1
JOIN f_faixas_playlists AS t2 ON t1.id_playlist = t2.fk_playlist
JOIN f_caracteristicas_faixa AS t3 ON t2.fk_track = t3.fk_track
GROUP BY t1.genero_playlist
ORDER BY t1.genero_playlist;

-- Esta consulta prepara os dados para um gráfico de dispersão.
-- A análise da correlação será feita visualmente no Power BI.
SELECT
    energy,
    danceability,
    track_popularity
FROM f_caracteristicas_faixa;

-- Como as características de áudio (energia, valência, etc.) se distribuem em faixas de alta vs. baixa popularidade?
SELECT
    -- Criamos uma categoria de popularidade para facilitar a análise
    CASE
        WHEN track_popularity > 78 THEN 'Alta Popularidade'
        WHEN track_popularity > 70 THEN 'Média Popularidade'
        ELSE 'Baixa Popularidade'
    END AS NivelPopularidade,
    AVG(energy) AS MediaEnergia,
    AVG(danceability) AS MediaDancabilidade,
    AVG(acousticness) AS MediaAcustica,
    AVG(tempo) AS MediaTempo,
    AVG(valence) AS MediaValencia -- Valência: medida de positividade da música
FROM f_caracteristicas_faixa
GROUP BY NivelPopularidade
ORDER BY NivelPopularidade;

-- 10 músicas mais populares
SELECT 
	t1.track_name,
    t4.nome_artista,
    t2.track_popularity
FROM
	dim_faixas AS t1
JOIN 
	f_caracteristicas_faixa AS t2 ON t1.track_id = t2.fk_track
JOIN
	f_albuns_artistas AS t3 ON t1.fk_album = t3.fk_album
JOIN
	dim_artistas AS t4 ON t3.fk_artista = t4.id_artista
ORDER BY
	t2.track_popularity DESC
LIMIT 10;


-- Verificando quais anos de lançcamento possuem a maior quantidade de faixas da nossa base de dados
SELECT
    YEAR(t2.track_album_release_date) AS ano_lancamento,
    COUNT(t1.track_id) AS quantidade_de_faixas
FROM
    dim_faixas AS t1
JOIN
    dim_albuns AS t2 ON t1.fk_album = t2.track_album_id
GROUP BY
    ano_lancamento
ORDER BY
    quantidade_de_faixas DESC;