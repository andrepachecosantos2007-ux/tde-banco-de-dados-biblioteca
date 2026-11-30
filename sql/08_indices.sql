USE biblioteca_tde;

/* Rodar depois de guardar o EXPLAIN das consultas sem os índices.
   O sistema já funciona sem eles; aqui vamos comparar o tempo e as leituras. */
CREATE INDEX idx_emprestimo_data ON emprestimo (data_emprestimo, data_prevista);
CREATE INDEX idx_emprestimo_leitor_data ON emprestimo (leitor_id, data_emprestimo, data_prevista);
CREATE INDEX idx_emprestimo_devolucao ON emprestimo (data_devolucao, multa);
CREATE INDEX idx_livro_titulo ON livro (titulo);
CREATE INDEX idx_leitor_nome ON leitor (nome);
CREATE INDEX idx_autor_nome ON autor (nome);
CREATE INDEX idx_reserva_situacao_data ON reserva (situacao, data_reserva);
