USE biblioteca_tde;

/* Rode este arquivo antes de criar os índices do script 08 e guarde os resultados.
   Depois rode o 08, repita este arquivo e compare os planos.
   As consultas são as mesmas de números 11, 12 e 13 do script 07. */

/* Consulta 11: empréstimos por período. */
EXPLAIN
SELECT id, data_emprestimo, data_prevista FROM emprestimo
WHERE data_emprestimo >= '2010-03-01' AND data_emprestimo < '2010-04-01';

EXPLAIN ANALYZE
SELECT id, data_emprestimo, data_prevista FROM emprestimo
WHERE data_emprestimo >= '2010-03-01' AND data_emprestimo < '2010-04-01';

/* Consulta 12: histórico do leitor 1 a partir de 2015. */
EXPLAIN
SELECT id, data_emprestimo, data_prevista FROM emprestimo
WHERE leitor_id = 1 AND data_emprestimo >= '2015-01-01'
ORDER BY data_emprestimo;

EXPLAIN ANALYZE
SELECT id, data_emprestimo, data_prevista FROM emprestimo
WHERE leitor_id = 1 AND data_emprestimo >= '2015-01-01'
ORDER BY data_emprestimo;

/* Consulta 13: devoluções por período. */
EXPLAIN
SELECT id, data_devolucao, multa FROM emprestimo
WHERE data_devolucao >= '2010-03-01' AND data_devolucao < '2010-04-01';

EXPLAIN ANALYZE
SELECT id, data_devolucao, multa FROM emprestimo
WHERE data_devolucao >= '2010-03-01' AND data_devolucao < '2010-04-01';
