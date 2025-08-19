-- SOLUÇÃO DOS ERROS DE DUPLICADAS NO PREENCHIMENTO DE DIM_ALBUNS

-- Primeiro, precisamos remover a restrição de chave estrangeira antes de remover a coluna.
-- O nome da constraint pode variar. Se o comando abaixo falhar, use `SHOW CREATE TABLE dim_albuns;` 
-- para encontrar o nome correto da constraint em 'FOREIGN KEY (`fk_artista`)'
ALTER TABLE dim_albuns DROP FOREIGN KEY dim_albuns_ibfk_1;

-- Agora, remova a coluna do artista da tabela de álbuns
ALTER TABLE dim_albuns DROP COLUMN fk_artista;

-- SOLUÇÃO: Criar uma Tabela de Junção f_albuns_artistas
-- Agora, criamos uma nova tabela que servirá como uma "ponte" entre álbuns e artistas.
-- Cada linha nesta tabela representará uma única associação "este álbum está associado a este artista".

CREATE TABLE f_albuns_artistas (
    fk_album VARCHAR(255) NOT NULL,
    fk_artista INT NOT NULL,
    -- A chave primária composta garante que não podemos associar o mesmo artista ao mesmo álbum mais de uma vez.
    PRIMARY KEY (fk_album, fk_artista),
    FOREIGN KEY (fk_album) REFERENCES dim_albuns(track_album_id),
    FOREIGN KEY (fk_artista) REFERENCES dim_artistas(id_artista)
);