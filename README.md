# Análise de Músicas Populares do Spotify com SQL e Power BI

## 📜 Introdução
Este projeto realiza uma análise completa de um dataset de músicas populares do Spotify, com o objetivo principal de aplicar e aprofundar conhecimentos em modelagem de dados e consultas SQL. Todo o processo de ETL (Extração, Transformação e Carga), desde a criação do banco de dados até a inserção e limpeza dos dados, foi conduzido utilizando MySQL. As análises e insights foram gerados através de consultas SQL e, posteriormente, visualizados em um dashboard interativo criado no Power BI.

O projeto documenta os desafios encontrados, como o tratamento de dados inconsistentes e a reestruturação do modelo de dados para lidar com relações complexas (muitos-para-muitos), e as soluções aplicadas.

## 🎯 Objetivos
* **Modelagem de Dados**: Estruturar um banco de dados relacional em formato Star Schema a partir de um arquivo CSV único.
* **ETL com SQL**: Desenvolver um processo robusto para carregar, limpar, transformar e popular as tabelas do banco de dados.
* **Análise de Dados com SQL**: Escrever consultas complexas para extrair insights, utilizando `JOINs`, `CTEs` (Common Table Expressions) e funções de agregação.
* **Visualização de Dados**: Conectar o banco de dados MySQL ao Power BI e criar um dashboard para apresentar os resultados da análise de forma visualmente atraente.
* **Aprendizado e Documentação**: Utilizar o projeto como uma ferramenta de aprendizado, documentando cada passo, problema e solução encontrada.

## 🛠️ Ferramentas Utilizadas
* **Banco de Dados**: MySQL Workbench
* **Linguagem de Consulta**: SQL
* **Visualização de Dados**: Power BI
* **Fonte de Dados**: Kaggle

## 📂 Estrutura do Projeto
O diretório do projeto está organizado da seguinte forma:

```
projeto_SQL_spotify/
│
├── 📊 dados/
│   └── high_popularity_spotify_data.csv
│
├── 🖼️ screenshots/
│   ├── dashboard_spotify.jpg
│   └── relacionamento_spotify.jpg
│
├── 💾 sql_scripts/
│   ├── 01_create_database.sql
│   ├── 02_create_table.sql
│   ├── 03_create_staging_table.sql
│   └── 04_load_csv.sql
│   ├── 05_correcao_formato_data.sql
│   ├── 06_entendendo_erro_duplicatas.sql
│   ├── 07_solucao_dim_albuns.sql
│   └── 08_erro_duplicatas_playlist.sql
│   ├── 09_insert_into.sql
│   ├── 10_queries_projeto.sql
│
└── 📈 projeto_SQL_spotify.pbix
```

* `dados/`: Contém o dataset original utilizado no projeto.
* `screenshots/`: Imagens do dashboard final e do modelo de dados no Power BI.
* `sql_scripts/`: Pasta com todos os scripts SQL utilizados, divididos por etapas do processo.
* `projeto_SQL_spotify.pbix`: O arquivo do projeto Power BI.

## ⚙️ Metodologia

### 1. Modelagem de Dados (Star Schema)
O primeiro passo foi a criação de um banco de dados (`spotify_db`) e a modelagem das tabelas. A partir de um único arquivo CSV, foram criadas tabelas de dimensão e fato para otimizar as consultas e normalizar os dados, seguindo o modelo Star Schema.

As tabelas criadas foram:
* **Tabelas Dimensão**:
    * `dim_artistas`
    * `dim_albuns`
    * `dim_faixas`
    * `dim_playlists`
* **Tabelas Fato**:
    * `f_caracteristicas_faixa`
    * `f_faixas_playlists`
    * `f_albuns_artistas` (criada posteriormente para resolver um problema de relacionamento)

O script para criação das tabelas pode ser encontrado em `sql_scripts/02_create_table.sql.sql`.

### 2. Processo de ETL (Extração, Transformação e Carga)

#### a. Carga dos Dados Brutos
Para carregar os dados do arquivo `high_popularity_spotify_data.csv`, foi utilizada uma **staging table** (`spotify_staging`). Esta tabela temporária recebeu todos os dados brutos, permitindo a limpeza e transformação antes de movê-los para as tabelas finais do modelo.

#### b. Limpeza e Transformação (Data Cleaning)
Durante o processo, foram identificados e corrigidos diversos problemas de inconsistência nos dados:

* **Formato de Datas**: A coluna `track_album_release_date` possuía formatos inconsistentes (YYYY, YYYY-MM, YYYY-MM-DD). A solução foi tratar a coluna como texto (`TEXT`), padronizar todos os registros para o formato `YYYY-MM-DD` usando `CONCAT` e `REGEXP`, e só então converter o tipo da coluna para `DATE`.

* **Relações Muitos-para-Muitos**: Ao tentar popular a tabela `dim_albuns`, foram encontrados erros de chave primária duplicada. A investigação revelou que um mesmo álbum (`track_album_id`) estava associado a múltiplos artistas, caracterizando uma relação N:M (muitos-para-muitos).
    * **Solução**: A coluna `fk_artista` foi removida de `dim_albuns` e uma tabela de junção, `f_albuns_artistas`, foi criada para mapear corretamente a relação entre álbuns e artistas. O mesmo problema foi identificado e solucionado de forma similar para as playlists.

O script detalhado com a carga e limpeza pode ser visto em nos arquivos 3 a 8 em `sql_scripts`.

#### c. Populando as Tabelas Finais
Após a limpeza na staging table, as tabelas dimensão e fato foram populadas utilizando `INSERT INTO ... SELECT`, garantindo a integridade dos dados e as relações corretas. O comando `INSERT IGNORE` foi utilizado para evitar erros de duplicatas em casos onde a chave primária já existia.

O script de povoamento das tabelas está em `sql_scripts/09_insert_into.sql`.

### 3. Análise de Dados com SQL
Com o banco de dados estruturado e populado, foram realizadas diversas consultas para responder a perguntas de negócio e explorar os dados. As principais análises incluem:

* Contagem total de faixas, artistas, álbuns e playlists.
* Ranking dos 10 artistas com o maior número de faixas totais (considerando colaborações).
* Análise da "assinatura de áudio" (dançabilidade, energia, volume, etc.) por gênero de playlist.
* Distribuição das características de áudio por nível de popularidade (Alta, Média, Baixa).
* Ranking das 10 músicas mais populares.
* Distribuição da quantidade de faixas por ano de lançamento.

As consultas completas estão disponíveis em `sql_scripts/10_queries_projeto.sql`.

### 4. Visualização de Dados no Power BI
As análises foram levadas para o Power BI para a criação de um dashboard. Foi utilizada uma abordagem híbrida:
1.  **Conexão Direta**: Conectou-se o Power BI diretamente ao banco de dados MySQL para importar as tabelas principais e recriar os relacionamentos.
2.  **Importação de Queries**: As consultas SQL mais complexas (como a análise de popularidade com `CASE WHEN` e o ranking de artistas com mais faixas na base de dados com `CTE`) foram importadas diretamente como novas tabelas, garantindo que a lógica de negócio criada no SQL fosse mantida.

O dashboard final inclui:
* **KPIs**: Cartões com os totais de faixas, artistas, álbuns e playlists.
* **Tabelas e Gráficos**: Visuais para os rankings de músicas e artistas, e para a análise de características de áudio.
* **Medidores**: Indicadores visuais para as médias gerais de dançabilidade, energia e valência.
* **Identidade Visual**: Uso de ícones e da paleta de cores do Spotify para criar uma experiência mais coesa e profissional.

![Dashboard Spotify](screenshots/dashboard_spotify.jpg)
*Figura 1: Dashboard final do projeto.*

![Modelo de Dados](screenshots/relacionamento_spotify.jpg)
*Figura 2: Modelo de dados Star Schema no Power BI.*

## 📊 Principais Insights
* **Popularidade e "Sentimento"**: Músicas de **Alta Popularidade** apresentaram uma média de valência (medida de positividade) ligeiramente **menor** (0.52) em comparação com as de média e baixa popularidade (0.53). Isso pode sugerir que músicas com um tom mais melancólico ou "nervoso" têm uma leve tendência a serem mais populares no dataset.
* **Perfil Geral das Músicas**: As músicas na base de dados são, em média, mais **dançantes (0.65)** e **energéticas (0.67)**, em uma escala de 0 a 1.
* **Músicas Recentes Dominam**: Cerca de **60%** das faixas no dataset foram lançadas entre **2020 e 2024**, mostrando uma forte tendência para músicas mais recentes.

## 💡 Aprendizados e Desafios
* **O Desafio do ETL**: A etapa de Extração, Transformação e Carga foi, mais uma vez, a mais desafiadora e demorada, exigindo uma investigação detalhada para corrigir inconsistências e erros de modelagem.
* **IA como Ferramenta de Apoio**: A inteligência artificial foi uma aliada poderosa para solucionar problemas complexos, não apenas fornecendo o código, mas explicando a lógica por trás das soluções, o que foi fundamental para o aprendizado.
* **Novos Conceitos de SQL**: O projeto permitiu o aprendizado prático de novos conceitos e funções, como o operador `REGEXP` para validação de padrões, o uso estratégico de uma `staging table`, e a aplicação de `CTEs` para consultas mais organizadas e complexas.
* **Importância da Modelagem**: A identificação e correção da relação muitos-para-muitos entre álbuns e artistas foi um aprendizado crucial sobre a importância de investigar os dados antes de finalizar o modelo relacional.