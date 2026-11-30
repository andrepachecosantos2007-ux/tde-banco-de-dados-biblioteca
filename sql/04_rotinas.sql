USE biblioteca_tde;
DELIMITER $$

CREATE FUNCTION fn_dias_atraso(prevista DATE, devolucao DATE)
RETURNS INT DETERMINISTIC NO SQL
RETURN GREATEST(DATEDIFF(devolucao, prevista), 0)$$

CREATE FUNCTION fn_calcular_multa(dias INT)
RETURNS DECIMAL(10,2) DETERMINISTIC NO SQL
RETURN GREATEST(dias, 0) * 1.50$$

/* Cada procedure cadastra, altera e exclui os dados. O Python consulta com SELECT.
   Assim, a conta do programa não precisa alterar as tabelas diretamente. */
CREATE PROCEDURE sp_salvar_autor(
    IN acao VARCHAR(10), IN codigo INT, IN nome_autor VARCHAR(120),
    IN pais VARCHAR(60))
SQL SECURITY DEFINER
BEGIN
    IF acao = 'inserir' THEN
        INSERT INTO autor (nome, nacionalidade) VALUES (nome_autor, pais);
    ELSEIF acao = 'alterar' THEN
        IF NOT EXISTS (SELECT 1 FROM autor WHERE id = codigo) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Autor não encontrado.';
        END IF;
        UPDATE autor SET nome = nome_autor, nacionalidade = pais WHERE id = codigo;
    ELSEIF acao = 'excluir' THEN
        DELETE FROM autor WHERE id = codigo;
        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Autor não encontrado.';
        END IF;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Operação inválida para autor.';
    END IF;
END$$

CREATE PROCEDURE sp_salvar_leitor(
    IN acao VARCHAR(10), IN codigo INT, IN nome_leitor VARCHAR(120),
    IN contato VARCHAR(150), IN numero VARCHAR(20), IN habilitado BOOLEAN)
SQL SECURITY DEFINER
BEGIN
    IF acao = 'inserir' THEN
        INSERT INTO leitor (nome, email, telefone, ativo)
        VALUES (nome_leitor, contato, numero, habilitado);
    ELSEIF acao = 'alterar' THEN
        IF NOT EXISTS (SELECT 1 FROM leitor WHERE id = codigo) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Leitor não encontrado.';
        END IF;
        UPDATE leitor SET nome = nome_leitor, email = contato, telefone = numero,
                          ativo = habilitado WHERE id = codigo;
    ELSEIF acao = 'excluir' THEN
        DELETE FROM leitor WHERE id = codigo;
        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Leitor não encontrado.';
        END IF;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Operação inválida para leitor.';
    END IF;
END$$

CREATE PROCEDURE sp_salvar_livro(
    IN acao VARCHAR(10), IN codigo INT, IN titulo_livro VARCHAR(180),
    IN numero_isbn VARCHAR(13), IN ano SMALLINT, IN categoria_codigo INT,
    IN editora_codigo INT)
SQL SECURITY DEFINER
BEGIN
    IF acao = 'inserir' THEN
        INSERT INTO livro (titulo, isbn, ano_publicacao, categoria_id, editora_id)
        VALUES (titulo_livro, numero_isbn, ano, categoria_codigo, editora_codigo);
    ELSEIF acao = 'alterar' THEN
        IF NOT EXISTS (SELECT 1 FROM livro WHERE id = codigo) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Livro não encontrado.';
        END IF;
        UPDATE livro SET titulo = titulo_livro, isbn = numero_isbn,
                         ano_publicacao = ano, categoria_id = categoria_codigo,
                         editora_id = editora_codigo WHERE id = codigo;
    ELSEIF acao = 'excluir' THEN
        DELETE FROM livro WHERE id = codigo;
        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Livro não encontrado.';
        END IF;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Operação inválida para livro.';
    END IF;
END$$

/* Bloqueia a cópia para não emprestar duas vezes ao mesmo tempo. */
CREATE PROCEDURE sp_emprestar(IN codigo_leitor INT, IN codigo_exemplar INT, IN prazo DATE)
SQL SECURITY DEFINER
BEGIN
    DECLARE estado VARCHAR(15) DEFAULT NULL;
    DECLARE leitor_ativo BOOLEAN DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT situacao INTO estado FROM exemplar WHERE id = codigo_exemplar FOR UPDATE;
    IF estado IS NULL OR estado <> 'disponivel' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Exemplar inexistente ou indisponível.';
    END IF;
    SELECT ativo INTO leitor_ativo FROM leitor WHERE id = codigo_leitor FOR UPDATE;
    IF leitor_ativo IS NULL OR leitor_ativo = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Leitor inexistente ou inativo.';
    END IF;
    UPDATE exemplar SET situacao = 'emprestado' WHERE id = codigo_exemplar;
    INSERT INTO emprestimo (exemplar_id, leitor_id, data_emprestimo, data_prevista)
    VALUES (codigo_exemplar, codigo_leitor, CURDATE(), prazo);
    COMMIT;
END$$

CREATE PROCEDURE sp_devolver(IN codigo_emprestimo INT)
SQL SECURITY DEFINER
BEGIN
    DECLARE codigo_exemplar INT DEFAULT NULL;
    DECLARE devolvido DATE DEFAULT NULL;
    DECLARE estado VARCHAR(15);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT exemplar_id INTO codigo_exemplar FROM emprestimo WHERE id = codigo_emprestimo;
    IF codigo_exemplar IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Empréstimo não encontrado.';
    END IF;
    /* Bloqueia primeiro o exemplar e depois o empréstimo, como na outra procedure. */
    SELECT situacao INTO estado FROM exemplar WHERE id = codigo_exemplar FOR UPDATE;
    SELECT data_devolucao INTO devolvido FROM emprestimo
    WHERE id = codigo_emprestimo FOR UPDATE;
    IF devolvido IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Este empréstimo já foi devolvido.';
    END IF;
    UPDATE emprestimo SET data_devolucao = CURDATE() WHERE id = codigo_emprestimo;
    UPDATE exemplar SET situacao = 'disponivel' WHERE id = codigo_exemplar;
    COMMIT;
END$$

CREATE PROCEDURE sp_reservar(IN codigo_leitor INT, IN codigo_livro INT)
SQL SECURITY DEFINER
BEGIN
    DECLARE habilitado BOOLEAN DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT ativo INTO habilitado FROM leitor WHERE id = codigo_leitor FOR UPDATE;
    IF habilitado IS NULL OR habilitado = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Leitor inexistente ou inativo.';
    END IF;
    IF EXISTS (SELECT 1 FROM reserva WHERE leitor_id = codigo_leitor
               AND livro_id = codigo_livro AND situacao = 'ativa') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O leitor já tem uma reserva ativa deste livro.';
    END IF;
    INSERT INTO reserva (livro_id, leitor_id) VALUES (codigo_livro, codigo_leitor);
    COMMIT;
END$$

CREATE PROCEDURE sp_cancelar_reserva(IN codigo INT)
SQL SECURITY DEFINER
BEGIN
    UPDATE reserva SET situacao = 'cancelada' WHERE id = codigo AND situacao = 'ativa';
    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reserva ativa não encontrada.';
    END IF;
END$$
DELIMITER ;
