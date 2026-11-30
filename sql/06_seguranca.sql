USE biblioteca_tde;

/* Troque os dois textos abaixo por senhas próprias antes de executar.
   Faça isso em uma cópia local. Não envie as senhas reais para o GitHub. */
CREATE USER IF NOT EXISTS 'biblioteca_admin'@'localhost'
    IDENTIFIED BY 'TROQUE_PELA_SENHA_ADMIN';
CREATE USER IF NOT EXISTS 'biblioteca_app'@'localhost'
    IDENTIFIED BY 'TROQUE_PELA_SENHA_APP';

GRANT ALL PRIVILEGES ON biblioteca_tde.* TO 'biblioteca_admin'@'localhost';
CREATE ROLE IF NOT EXISTS 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.categoria TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.editora TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.autor TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.livro TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.leitor TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.exemplar TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.vw_catalogo TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.vw_emprestimos_abertos TO 'biblioteca_operador';
GRANT SELECT ON biblioteca_tde.vw_reservas_ativas TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_salvar_autor TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_salvar_leitor TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_salvar_livro TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_emprestar TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_devolver TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_reservar TO 'biblioteca_operador';
GRANT EXECUTE ON PROCEDURE biblioteca_tde.sp_cancelar_reserva TO 'biblioteca_operador';
GRANT 'biblioteca_operador' TO 'biblioteca_app'@'localhost';
SET DEFAULT ROLE 'biblioteca_operador' TO 'biblioteca_app'@'localhost';
