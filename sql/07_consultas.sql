USE biblioteca_tde;

/* 01. Quais livros estão no catálogo e quantos exemplares estão livres? */
SELECT * FROM vw_catalogo ORDER BY titulo;

/* 02. Quem está com cada exemplar emprestado? JOIN de quatro tabelas. */
SELECT em.id, le.nome, li.titulo, ex.codigo, em.data_prevista
FROM emprestimo em
JOIN leitor le ON le.id = em.leitor_id
JOIN exemplar ex ON ex.id = em.exemplar_id
JOIN livro li ON li.id = ex.livro_id
WHERE em.data_devolucao IS NULL;

/* 03. Quais livros já tiveram pelo menos cem empréstimos? */
SELECT li.titulo, COUNT(*) AS total
FROM emprestimo em
JOIN exemplar ex ON ex.id = em.exemplar_id
JOIN livro li ON li.id = ex.livro_id
GROUP BY li.id, li.titulo HAVING COUNT(*) >= 100 ORDER BY total DESC;

/* 04. Quanto cada leitor deve de multa estimada pelos empréstimos abertos?
   Usa as duas funções para fazer a conta. A multa é R$ 1,50 por dia. */
SELECT le.id, le.nome,
       SUM(fn_calcular_multa(fn_dias_atraso(em.data_prevista, CURDATE()))) AS multa_estimada
FROM emprestimo em JOIN leitor le ON le.id = em.leitor_id
WHERE em.data_devolucao IS NULL GROUP BY le.id, le.nome;

/* 05. Quais autores participaram de cada livro e em qual ordem? */
SELECT l.titulo, a.nome, la.ordem_autoria
FROM livro_autor la JOIN livro l ON l.id = la.livro_id
JOIN autor a ON a.id = la.autor_id ORDER BY l.titulo, la.ordem_autoria;

/* 06. Quais leitores têm reservas ativas? */
SELECT * FROM vw_reservas_ativas ORDER BY data_reserva, id;

/* 07. Quais livros ainda não foram emprestados? A subconsulta confere cada livro. */
SELECT l.id, l.titulo FROM livro l
WHERE NOT EXISTS (SELECT 1 FROM exemplar ex JOIN emprestimo em ON em.exemplar_id = ex.id
                  WHERE ex.livro_id = l.id);

/* 08. Qual foi o total de empréstimos por categoria e sua posição no ranking?
   A CTE soma por categoria, e a função de janela monta o ranking. */
WITH totais AS (
    SELECT c.id, c.nome, COUNT(*) AS quantidade
    FROM categoria c JOIN livro l ON l.categoria_id = c.id
    JOIN exemplar ex ON ex.livro_id = l.id
    JOIN emprestimo em ON em.exemplar_id = ex.id GROUP BY c.id, c.nome
)
SELECT nome, quantidade, DENSE_RANK() OVER (ORDER BY quantidade DESC) AS posicao
FROM totais ORDER BY posicao, nome;

/* 09. Quantos livros existem por editora? */
SELECT ed.nome, COUNT(l.id) AS livros FROM editora ed
LEFT JOIN livro l ON l.editora_id = ed.id GROUP BY ed.id, ed.nome;

/* 10. Quantos empréstimos foram feitos por mês? */
SELECT DATE_FORMAT(data_emprestimo, '%Y-%m') AS mes, COUNT(*) AS total
FROM emprestimo GROUP BY mes ORDER BY mes;

/* 11. Quais empréstimos foram feitos em março de 2010? Usada no teste dos índices. */
SELECT id, data_emprestimo, data_prevista FROM emprestimo
WHERE data_emprestimo >= '2010-03-01' AND data_emprestimo < '2010-04-01';

/* 12. Qual foi o histórico recente do leitor 1? Usada no teste dos índices. */
SELECT id, data_emprestimo, data_prevista FROM emprestimo
WHERE leitor_id = 1 AND data_emprestimo >= '2015-01-01'
ORDER BY data_emprestimo;

/* 13. Quais devoluções foram feitas em março de 2010? Usada no teste dos índices. */
SELECT id, data_devolucao, multa FROM emprestimo
WHERE data_devolucao >= '2010-03-01' AND data_devolucao < '2010-04-01';
