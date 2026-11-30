USE biblioteca_tde;

/* Mostra o catálogo e quantas cópias estão disponíveis. */
CREATE VIEW vw_catalogo AS
SELECT l.id, l.titulo, l.isbn, c.nome AS categoria, ed.nome AS editora,
       COUNT(e.id) AS total_exemplares,
       SUM(CASE WHEN e.situacao = 'disponivel' THEN 1 ELSE 0 END) AS disponiveis
FROM livro l
JOIN categoria c ON c.id = l.categoria_id
JOIN editora ed ON ed.id = l.editora_id
LEFT JOIN exemplar e ON e.livro_id = l.id
GROUP BY l.id, l.titulo, l.isbn, c.nome, ed.nome;

CREATE VIEW vw_emprestimos_abertos AS
SELECT em.id, le.nome AS leitor, li.titulo, ex.codigo,
       em.data_emprestimo, em.data_prevista,
       GREATEST(DATEDIFF(CURDATE(), em.data_prevista), 0) AS dias_atraso
FROM emprestimo em
JOIN leitor le ON le.id = em.leitor_id
JOIN exemplar ex ON ex.id = em.exemplar_id
JOIN livro li ON li.id = ex.livro_id
WHERE em.data_devolucao IS NULL;

CREATE VIEW vw_reservas_ativas AS
SELECT r.id, l.titulo, le.nome AS leitor, r.data_reserva
FROM reserva r
JOIN livro l ON l.id = r.livro_id
JOIN leitor le ON le.id = r.leitor_id
WHERE r.situacao = 'ativa';
