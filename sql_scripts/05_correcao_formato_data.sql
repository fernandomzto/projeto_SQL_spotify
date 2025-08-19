-- Verificação de data
-- Na tabela staging, criei a coluna track_release_data como TEXT 
SELECT track_album_release_date
FROM spotify_staging
WHERE track_album_release_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';
-- (REGEXP é o operador de expressões regulares. No caso, verifica se a string segue um padrão determinado.alter
-- ^ e $ são âncoras de início e fim. Garantem que a string siga exatamente esse formato
-- [0-9]{4} indicam os 4 dígitos do ano. [0-9]{2} indicam os dígitos do mês e [0-9]{2} os dias
-- Logo estou buscando os registros que não estão no formato YYYY-MM-DD (NOT REGEXP)

UPDATE spotify_staging
SET track_album_release_date = CONCAT(track_album_release_date, '-01-01')
WHERE track_album_release_date REGEXP '^[0-9]{4}$';
-- Aqui estou atulizando a tabela staging
-- Busquei na coluna de data (no momento está em formato TEXT) os registros que tem apenas o padrão YYYY
-- Uma vez encontrados esses registros, concatenei com a string -01-01 para atribuir um mês e um dia (YYYY-01-01)

UPDATE spotify_staging
SET track_album_release_date = CONCAT(track_album_release_date, '-01')
WHERE track_album_release_date REGEXP '^[0-9]{4}-[0-9]{2}$';
-- Outra atualização da tabela staging
-- Buscando os registros que tem o formato YYYY-MM, sem o dia
-- Concatenando nesses registros a string 01 para atribuir um dia nessa data (YYYY-MM-01)

SELECT *
FROM spotify_staging
WHERE track_album_release_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';
-- Verificando se existe alguma string fora do padrão esperado (YYYY-MM-DD)

ALTER TABLE spotify_staging 
MODIFY COLUMN track_album_release_date DATE;
-- Finalmente transformando a string para o formato de data