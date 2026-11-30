# Medição: antes

Data: 2026-11-29 11:38:31

{'versao': '8.0.46', 'porta': 3307}

## Consulta 11

```sql
SELECT id, data_emprestimo, data_prevista FROM emprestimo WHERE data_emprestimo >= '2010-03-01' AND data_emprestimo < '2010-04-01';
```

EXPLAIN:

```text
{'id': 1, 'select_type': 'SIMPLE', 'table': 'emprestimo', 'partitions': None, 'type': 'ALL', 'possible_keys': None, 'key': None, 'key_len': None, 'ref': None, 'rows': 9777, 'filtered': 11.11, 'Extra': 'Using where'}
```

EXPLAIN ANALYZE:

```text
-> Filter: ((emprestimo.data_emprestimo >= DATE'2010-03-01') and (emprestimo.data_emprestimo < DATE'2010-04-01'))  (cost=986 rows=1086) (actual time=0.974..1.79 rows=48 loops=1)
    -> Table scan on emprestimo  (cost=986 rows=9777) (actual time=0.0903..1.3 rows=10002 loops=1)

```

Registros retornados: 48.
Tempos de execução e leitura no cliente (ms): [2.2940999997445033, 2.2291000004770467, 2.2231000002648216, 2.1822999997311854, 2.32030000006489].
Mediana (ms): 2.2291.

## Consulta 12

```sql
SELECT id, data_emprestimo, data_prevista FROM emprestimo WHERE leitor_id = 1 AND data_emprestimo >= '2015-01-01' ORDER BY data_emprestimo;
```

EXPLAIN:

```text
{'id': 1, 'select_type': 'SIMPLE', 'table': 'emprestimo', 'partitions': None, 'type': 'ref', 'possible_keys': 'fk_emprestimo_leitor', 'key': 'fk_emprestimo_leitor', 'key_len': '4', 'ref': 'const', 'rows': 2509, 'filtered': 33.33, 'Extra': 'Using where; Using filesort'}
```

EXPLAIN ANALYZE:

```text
-> Sort: emprestimo.data_emprestimo  (cost=108 rows=2509) (actual time=1.79..1.8 rows=445 loops=1)
    -> Filter: (emprestimo.data_emprestimo >= DATE'2015-01-01')  (cost=108 rows=2509) (actual time=1.54..1.72 rows=445 loops=1)
        -> Index lookup on emprestimo using fk_emprestimo_leitor (leitor_id=1)  (cost=108 rows=2509) (actual time=0.17..1.62 rows=2509 loops=1)

```

Registros retornados: 445.
Tempos de execução e leitura no cliente (ms): [4.307200000766898, 4.696999999396212, 4.512000000431726, 4.630100000213133, 4.716000000371423].
Mediana (ms): 4.6301.

## Consulta 13

```sql
SELECT id, data_devolucao, multa FROM emprestimo WHERE data_devolucao >= '2010-03-01' AND data_devolucao < '2010-04-01';
```

EXPLAIN:

```text
{'id': 1, 'select_type': 'SIMPLE', 'table': 'emprestimo', 'partitions': None, 'type': 'ALL', 'possible_keys': None, 'key': None, 'key_len': None, 'ref': None, 'rows': 9777, 'filtered': 11.11, 'Extra': 'Using where'}
```

EXPLAIN ANALYZE:

```text
-> Filter: ((emprestimo.data_devolucao >= DATE'2010-03-01') and (emprestimo.data_devolucao < DATE'2010-04-01'))  (cost=986 rows=1086) (actual time=0.984..1.82 rows=45 loops=1)
    -> Table scan on emprestimo  (cost=986 rows=9777) (actual time=0.0936..1.32 rows=10002 loops=1)

```

Registros retornados: 45.
Tempos de execução e leitura no cliente (ms): [2.1692000000257394, 2.1043999995526974, 2.083300000776944, 2.3866999999881955, 2.3351999998340034].
Mediana (ms): 2.1692.
