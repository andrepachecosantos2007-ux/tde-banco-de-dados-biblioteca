/* Cria o banco deste trabalho sem apagar os que já existem. */
CREATE DATABASE biblioteca_tde CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE biblioteca_tde;

CREATE TABLE categoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE editora (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE autor (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    nacionalidade VARCHAR(60) NOT NULL DEFAULT 'Não informada',
    CONSTRAINT ck_autor_nome CHECK (CHAR_LENGTH(TRIM(nome)) > 0)
) ENGINE=InnoDB;

CREATE TABLE livro (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(180) NOT NULL,
    isbn VARCHAR(13) NOT NULL UNIQUE,
    ano_publicacao SMALLINT NOT NULL,
    categoria_id INT NOT NULL,
    editora_id INT NOT NULL,
    CONSTRAINT ck_livro_titulo CHECK (CHAR_LENGTH(TRIM(titulo)) > 0),
    CONSTRAINT ck_livro_ano CHECK (ano_publicacao BETWEEN 1450 AND 2100),
    CONSTRAINT ck_livro_isbn CHECK (CHAR_LENGTH(isbn) = 13),
    CONSTRAINT fk_livro_categoria FOREIGN KEY (categoria_id)
        REFERENCES categoria(id) ON DELETE RESTRICT,
    CONSTRAINT fk_livro_editora FOREIGN KEY (editora_id)
        REFERENCES editora(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE livro_autor (
    livro_id INT NOT NULL,
    autor_id INT NOT NULL,
    ordem_autoria SMALLINT NOT NULL DEFAULT 1,
    PRIMARY KEY (livro_id, autor_id),
    CONSTRAINT uq_livro_ordem UNIQUE (livro_id, ordem_autoria),
    CONSTRAINT ck_ordem_autoria CHECK (ordem_autoria > 0),
    CONSTRAINT fk_livro_autor_livro FOREIGN KEY (livro_id)
        REFERENCES livro(id) ON DELETE CASCADE,
    CONSTRAINT fk_livro_autor_autor FOREIGN KEY (autor_id)
        REFERENCES autor(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE exemplar (
    id INT AUTO_INCREMENT PRIMARY KEY,
    livro_id INT NOT NULL,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    situacao VARCHAR(15) NOT NULL DEFAULT 'disponivel',
    CONSTRAINT ck_exemplar_situacao
        CHECK (situacao IN ('disponivel', 'emprestado', 'inativo')),
    CONSTRAINT fk_exemplar_livro FOREIGN KEY (livro_id)
        REFERENCES livro(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE leitor (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_leitor_nome CHECK (CHAR_LENGTH(TRIM(nome)) > 0),
    CONSTRAINT ck_leitor_ativo CHECK (ativo IN (0, 1))
) ENGINE=InnoDB;

CREATE TABLE emprestimo (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exemplar_id INT NOT NULL,
    leitor_id INT NOT NULL,
    data_emprestimo DATE NOT NULL,
    data_prevista DATE NOT NULL,
    data_devolucao DATE,
    multa DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT ck_emprestimo_prazo CHECK (data_prevista >= data_emprestimo),
    CONSTRAINT ck_emprestimo_devolucao
        CHECK (data_devolucao IS NULL OR data_devolucao >= data_emprestimo),
    CONSTRAINT ck_emprestimo_multa CHECK (multa >= 0),
    CONSTRAINT fk_emprestimo_exemplar FOREIGN KEY (exemplar_id)
        REFERENCES exemplar(id) ON DELETE RESTRICT,
    CONSTRAINT fk_emprestimo_leitor FOREIGN KEY (leitor_id)
        REFERENCES leitor(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE reserva (
    id INT AUTO_INCREMENT PRIMARY KEY,
    livro_id INT NOT NULL,
    leitor_id INT NOT NULL,
    data_reserva DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    situacao VARCHAR(12) NOT NULL DEFAULT 'ativa',
    CONSTRAINT ck_reserva_situacao CHECK (situacao IN ('ativa', 'cancelada')),
    CONSTRAINT fk_reserva_livro FOREIGN KEY (livro_id)
        REFERENCES livro(id) ON DELETE RESTRICT,
    CONSTRAINT fk_reserva_leitor FOREIGN KEY (leitor_id)
        REFERENCES leitor(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
