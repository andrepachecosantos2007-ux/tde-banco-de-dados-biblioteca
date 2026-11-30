USE biblioteca_tde;

/* Os nomes e contatos abaixo são dados de exemplo. */
INSERT INTO categoria (nome) VALUES ('Literatura'), ('Ciências'), ('História'), ('Tecnologia');
INSERT INTO editora (nome) VALUES ('Editora Horizonte'), ('Editora Aprender'), ('Editora Caminhos');
INSERT INTO autor (nome, nacionalidade) VALUES
    ('Ana Lima', 'Brasileira'), ('Bruno Costa', 'Brasileira'),
    ('Carla Souza', 'Portuguesa'), ('Daniel Reis', 'Brasileira');

INSERT INTO livro (titulo, isbn, ano_publicacao, categoria_id, editora_id) VALUES
    ('Caminhos da leitura', '9780000000019', 2020, 1, 1),
    ('Ciência no cotidiano', '9780000000026', 2021, 2, 2),
    ('Histórias da cidade', '9780000000033', 2019, 3, 3),
    ('Primeiros passos em programação', '9780000000040', 2023, 4, 2),
    ('Contos da praça', '9780000000057', 2022, 1, 1),
    ('Conhecendo as plantas', '9780000000064', 2024, 2, 3);

INSERT INTO livro_autor (livro_id, autor_id, ordem_autoria) VALUES
    (1, 1, 1), (2, 2, 1), (2, 3, 2), (3, 3, 1), (4, 4, 1), (5, 1, 1), (6, 2, 1);

INSERT INTO exemplar (livro_id, codigo) VALUES
    (1, 'EX001'), (1, 'EX002'), (2, 'EX003'), (2, 'EX004'),
    (3, 'EX005'), (3, 'EX006'), (4, 'EX007'), (4, 'EX008'),
    (5, 'EX009'), (5, 'EX010'), (6, 'EX011'), (6, 'EX012');

INSERT INTO leitor (nome, email, telefone, ativo) VALUES
    ('Leitor Ana', 'ana@example.com', '11900000001', TRUE),
    ('Leitor Bruno', 'bruno@example.com', '11900000002', TRUE),
    ('Leitor Carla', 'carla@example.com', '11900000003', TRUE),
    ('Leitor Daniel', 'daniel@example.com', NULL, TRUE),
    ('Leitor Elisa', 'elisa@example.com', NULL, FALSE);

/* Gera os empréstimos antigos sem usar a mesma cópia em dois períodos ao mesmo
   tempo. A procedure serve só para a carga e é removida depois. */
DELIMITER $$
CREATE PROCEDURE carregar_historico()
BEGIN
    DECLARE numero INT DEFAULT 0;
    DECLARE inicio DATE;
    WHILE numero < 10000 DO
        SET inicio = DATE_ADD('2000-01-01', INTERVAL (numero DIV 12) * 8 DAY);
        INSERT INTO emprestimo
            (exemplar_id, leitor_id, data_emprestimo, data_prevista, data_devolucao, multa)
        VALUES
            (MOD(numero, 12) + 1, MOD(numero DIV 12, 4) + 1,
             inicio, DATE_ADD(inicio, INTERVAL 7 DAY),
             DATE_ADD(inicio, INTERVAL 5 + MOD(numero, 4) DAY),
             IF(MOD(numero, 4) = 3, 1.50, 0.00));
        SET numero = numero + 1;
    END WHILE;
END$$
DELIMITER ;
START TRANSACTION;
CALL carregar_historico();
COMMIT;
DROP PROCEDURE carregar_historico;

/* Deixa dois empréstimos abertos para mostrar atraso e devolução no menu. */
INSERT INTO emprestimo (exemplar_id, leitor_id, data_emprestimo, data_prevista) VALUES
    (1, 1, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
    (3, 2, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 7 DAY));
UPDATE exemplar SET situacao = 'emprestado' WHERE id IN (1, 3);

INSERT INTO reserva (livro_id, leitor_id) VALUES (1, 3), (2, 4);
