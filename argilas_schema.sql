-- =========================================================
-- Banco de Dados: argilas
-- Versao: 1.0
-- Descricao: Esquema para dados de argilas e argilominerais
-- Autor conceitual: Alexandre Ribas Semeler
-- =========================================================

BEGIN;

-- ---------------------------------------------------------
-- 1. Tabelas "raiz" (sem dependencias externas)
-- ---------------------------------------------------------

-- Tabela que registra cada especie de argilomineral, com
-- metadados mineralogicos, estruturais, geologicos e
-- localizacao aproximada de ocorrencia. Funciona como
-- tabela-mestra do dominio mineralogico.
CREATE TABLE argilomineral (
    id_argilomineral       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome_argilomineral     VARCHAR(100) NOT NULL,
    grupo_mineral          VARCHAR(100),
    descricao              TEXT,
    estrutura_cristalina   TEXT,
    propriedades_especiais TEXT,
    origem_formacao        TEXT,
    latitude               NUMERIC(9,6),
    longitude              NUMERIC(9,6),
    era_geologica          VARCHAR(100),
    formacao_geologica     VARCHAR(100),
    usos_aplicacoes        TEXT
);

COMMENT ON TABLE argilomineral IS
'Tabela-mestra de especies de argilominerais, reunindo identidade, grupo mineralogico, descricao, estrutura cristalina, propriedades especiais e contexto geologico de ocorrencia.';

-- Tabela que registra os metodos e tecnicas analiticas
-- usados para identificar argilominerais (DRX, MEV, FRX,
-- TG/DSC, FTIR etc.). Funciona como vocabulario controlado
-- de procedimentos de identificacao.
CREATE TABLE metodos_identificacao (
    id_metodo           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    descricao           TEXT,
    tecnicas_utilizadas TEXT
);

COMMENT ON TABLE metodos_identificacao IS
'Vocabulário de metodos e tecnicas analiticas utilizados na identificacao de argilominerais.';

-- Tabela que cataloga pesquisadores envolvidos em coleta,
-- analise e publicacao: nome, instituicao, contatos,
-- e identificador ORCID.
CREATE TABLE pesquisador (
    id_pesquisador  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    instituicao     VARCHAR(100),
    contato         VARCHAR(100),
    email           VARCHAR(100),
    orcid           VARCHAR(100)
);

COMMENT ON TABLE pesquisador IS
'Catálogo de pesquisadores relacionados a coletas de campo, análises laboratoriais e publicações científicas.';

-- Tabela que descreve metodologias de coleta de campo:
-- nome, descricao, equipamentos usados e objetivos.
-- Funciona como vocabulario de abordagens de amostragem.
CREATE TABLE metodologias_coleta_campo (
    id_metodologia        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome                  VARCHAR(100),
    descricao             TEXT,
    equipamento_utilizado TEXT,
    objetivo              TEXT
);

COMMENT ON TABLE metodologias_coleta_campo IS
'Vocabulário descritivo de metodologias de coleta de campo (amostragem, perfuração, perfis etc.), com equipamentos e objetivos.';

-- Tabela que registra equipamentos de campo e laboratorio,
-- incluindo nome, descricao, fabricante e um campo para
-- arquivos digitais (laudos, resultados brutos).
CREATE TABLE equipamento (
    id_equipamento  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome            VARCHAR(100) NOT NULL,
    descricao       TEXT,
    fabricante      VARCHAR(100),
    arquivo_digital BYTEA
);

COMMENT ON TABLE equipamento IS
'Inventário de equipamentos utilizados em campo e laboratório, incluindo eventuais arquivos digitais de resultados.';

-- ---------------------------------------------------------
-- 2. Tabelas que dependem das "raiz"
-- ---------------------------------------------------------

-- Tabela que representa campanhas ou atividades de pesquisa
-- de campo, com local, data e pesquisador responsavel.
-- Agrupa conjuntos de amostras por expedicao.
CREATE TABLE pesquisa_campo (
    id_pesquisa     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    local           VARCHAR(100),
    data_coleta     DATE,
    id_pesquisador  INTEGER,
    CONSTRAINT fk_pesquisa_pesquisador
        FOREIGN KEY (id_pesquisador)
        REFERENCES pesquisador (id_pesquisador)
);

COMMENT ON TABLE pesquisa_campo IS
'Registros de campanhas e atividades de pesquisa de campo, associadas a um pesquisador responsável.';

-- Tabela que representa unidades fisicas coletadas em campo
-- e enviadas ao laboratorio. Cada amostra se vincula a um
-- argilomineral e opcionalmente a uma pesquisa de campo.
CREATE TABLE amostra (
    id_amostra        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    data_coleta       DATE,
    local_coleta      TEXT,
    tipo_amostra      VARCHAR(100),
    id_argilomineral  INTEGER NOT NULL,
    id_pesquisa       INTEGER,
    latitude          NUMERIC(9,6),
    longitude         NUMERIC(9,6),
    CONSTRAINT fk_amostra_argilomineral
        FOREIGN KEY (id_argilomineral)
        REFERENCES argilomineral (id_argilomineral),
    CONSTRAINT fk_amostra_pesquisa
        FOREIGN KEY (id_pesquisa)
        REFERENCES pesquisa_campo (id_pesquisa)
);

COMMENT ON TABLE amostra IS
'Unidades fisicas coletadas em campo, associadas a espécies de argilominerais e a campanhas de pesquisa.';

-- Tabela que organiza informacoes geologicas sobre a gênese
-- dos argilominerais: ambiente de formacao, tipo de rocha,
-- era e formacao geologica, permitindo multiplos contextos
-- por especie.
CREATE TABLE origem_formacao (
    id_origem          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ambiente_formacao  VARCHAR(100),
    tipo_rocha         VARCHAR(100),
    era_geologica      VARCHAR(100),
    formacao_geologica VARCHAR(100),
    id_argilomineral   INTEGER NOT NULL,
    CONSTRAINT fk_origem_argilomineral
        FOREIGN KEY (id_argilomineral)
        REFERENCES argilomineral (id_argilomineral)
);

COMMENT ON TABLE origem_formacao IS
'Metadados geológicos de origem e formação dos argilominerais, vinculados a cada espécie.';

-- Tabela que documenta usos e aplicacoes dos
-- argilominerais em contextos industriais, tecnologicos
-- e científicos.
CREATE TABLE usos_aplicacoes (
    id_uso                 INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    descricao              TEXT,
    aplicacoes_industriais TEXT,
    tecnologicas           TEXT,
    cientificas            TEXT,
    id_argilomineral       INTEGER NOT NULL,
    CONSTRAINT fk_usos_argilomineral
        FOREIGN KEY (id_argilomineral)
        REFERENCES argilomineral (id_argilomineral)
);

COMMENT ON TABLE usos_aplicacoes IS
'Documentação de usos industriais, tecnológicos e científicos associados a cada argilomineral.';

-- Tabela que armazena metadados bibliograficos de
-- produtos cientificos (artigos, teses, relatorios, livros)
-- relacionados ao universo das argilas e argilominerais.
CREATE TABLE publicacao (
    id_publicacao   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo          TEXT NOT NULL,
    ano_publicacao  SMALLINT,
    tipo_documento  VARCHAR(50),
    doi             VARCHAR(100),
    id_pesquisador  INTEGER,
    CONSTRAINT fk_publicacao_pesquisador
        FOREIGN KEY (id_pesquisador)
        REFERENCES pesquisador (id_pesquisador)
);

COMMENT ON TABLE publicacao IS
'Metadados de publicações científicas (artigos, teses, relatórios, livros) relacionadas a argilas e argilominerais.';

-- ---------------------------------------------------------
-- 3. Tabelas que dependem de niveis anteriores
-- ---------------------------------------------------------

-- Tabela que modela a composicao quimica global de uma
-- amostra, reunindo descricao dos componentes e proporcoes.
CREATE TABLE composicao_quimica (
    id_composicao         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    descricao_componentes TEXT,
    proporcoes            TEXT,
    id_amostra            INTEGER NOT NULL,
    CONSTRAINT fk_composicao_amostra
        FOREIGN KEY (id_amostra)
        REFERENCES amostra (id_amostra)
);

COMMENT ON TABLE composicao_quimica IS
'Caracterização da composição química global de amostras, com descrição de componentes e proporções.';

-- Tabela que representa autores vinculados a uma publicacao,
-- complementando o autor principal registrado em PUBLICACAO.
CREATE TABLE autor_publicacao (
    id_autor      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome          VARCHAR(100) NOT NULL,
    orcid         VARCHAR(100),
    id_publicacao INTEGER NOT NULL,
    CONSTRAINT fk_autor_publicacao
        FOREIGN KEY (id_publicacao)
        REFERENCES publicacao (id_publicacao)
);

COMMENT ON TABLE autor_publicacao IS
'Autores associados a publicações, incluindo coautorias com identificador ORCID.';

-- Tabela que registra analises laboratoriais realizadas
-- sobre amostras, seus resultados, datas e equipamentos
-- utilizados.
CREATE TABLE analise_amostra (
    id_analise     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    descricao      TEXT,
    resultado      TEXT,
    data_analise   DATE,
    id_amostra     INTEGER NOT NULL,
    id_equipamento INTEGER,
    CONSTRAINT fk_analise_amostra
        FOREIGN KEY (id_amostra)
        REFERENCES amostra (id_amostra),
    CONSTRAINT fk_analise_equipamento
        FOREIGN KEY (id_equipamento)
        REFERENCES equipamento (id_equipamento)
);

COMMENT ON TABLE analise_amostra IS
'Registros de análises laboratoriais sobre amostras, conectando material, equipamento e resultados.';

-- ---------------------------------------------------------
-- 4. Tabelas de associacao (N:M)
-- ---------------------------------------------------------

-- Tabela de associacao entre publicacoes e amostras,
-- indicando quais materiais sustentam cada produto
-- cientifico.
CREATE TABLE publicacao_amostra (
    id_publicacao_amostra INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_publicacao         INTEGER NOT NULL,
    id_amostra            INTEGER NOT NULL,
    observacao            TEXT,
    CONSTRAINT fk_pubam_publicacao
        FOREIGN KEY (id_publicacao)
        REFERENCES publicacao (id_publicacao),
    CONSTRAINT fk_pubam_amostra
        FOREIGN KEY (id_amostra)
        REFERENCES amostra (id_amostra),
    CONSTRAINT uq_pubam UNIQUE (id_publicacao, id_amostra)
);

COMMENT ON TABLE publicacao_amostra IS
'Tabela de associação que vincula publicações às amostras citadas ou utilizadas.';

-- Tabela de associacao entre publicacoes e especies de
-- argilominerais, indicando quais minerais sao discutidos
-- em cada obra.
CREATE TABLE publicacao_argilomineral (
    id_publicacao_argilomineral INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_publicacao               INTEGER NOT NULL,
    id_argilomineral            INTEGER NOT NULL,
    observacao                  TEXT,
    CONSTRAINT fk_pubarg_publicacao
        FOREIGN KEY (id_publicacao)
        REFERENCES publicacao (id_publicacao),
    CONSTRAINT fk_pubarg_argilomineral
        FOREIGN KEY (id_argilomineral)
        REFERENCES argilomineral (id_argilomineral),
    CONSTRAINT uq_pubarg UNIQUE (id_publicacao, id_argilomineral)
);

COMMENT ON TABLE publicacao_argilomineral IS
'Tabela de associação que vincula publicações às espécies de argilominerais discutidas.';

-- Tabela de associacao entre pesquisas de campo e
-- metodologias de coleta utilizadas em cada campanha.
CREATE TABLE pesquisa_metodologia_campo (
    id_pesquisa_metodologia INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_pesquisa             INTEGER NOT NULL,
    id_metodologia          INTEGER NOT NULL,
    observacao              TEXT,
    CONSTRAINT fk_pesqmet_pesquisa
        FOREIGN KEY (id_pesquisa)
        REFERENCES pesquisa_campo (id_pesquisa),
    CONSTRAINT fk_pesqmet_metodologia
        FOREIGN KEY (id_metodologia)
        REFERENCES metodologias_coleta_campo (id_metodologia),
    CONSTRAINT uq_pesqmet UNIQUE (id_pesquisa, id_metodologia)
);

COMMENT ON TABLE pesquisa_metodologia_campo IS
'Associação entre campanhas de pesquisa de campo e metodologias de coleta empregadas.';

-- Tabela de associacao entre analises de amostra e
-- metodos de identificacao, permitindo multiplos metodos
-- por analise.
CREATE TABLE analise_metodo_identificacao (
    id_analise_metodo INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_analise        INTEGER NOT NULL,
    id_metodo         INTEGER NOT NULL,
    ordem_aplicacao   SMALLINT,
    observacao        TEXT,
    CONSTRAINT fk_anmet_analise
        FOREIGN KEY (id_analise)
        REFERENCES analise_amostra (id_analise),
    CONSTRAINT fk_anmet_metodo
        FOREIGN KEY (id_metodo)
        REFERENCES metodos_identificacao (id_metodo),
    CONSTRAINT uq_anmet UNIQUE (id_analise, id_metodo)
);

COMMENT ON TABLE analise_metodo_identificacao IS
'Associação entre análises de amostra e métodos de identificação empregados (um ou mais métodos por análise).';

COMMIT;
