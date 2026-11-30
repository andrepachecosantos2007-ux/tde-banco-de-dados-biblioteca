# Medição: depois

Data: 2026-11-29 11:38:32

{'versao': '8.0.46', 'porta': 3307}

## Consulta 11

```sql
SELECT id, data_emprestimo, data_prevista FROM emprestimo WHERE data_emprestimo >= '2010-03-01' AND data_emprestimo < '2010-04-01';
```

EXPLAIN:

```text
{'id': 1, 'select_type': 'SIMPLE', 'table': 'emprestimo', 'partitions': None, 'type': 'range', 'possible_keys': 'idx_emprestimo_data,idx_emprestimo_leitor_data', 'key': 'idx_emprestimo_data', 'key_len': '3', 'ref': None, 'rows': 48, 'filtered': 100.0, 'Extra': 'Using where; Using index'}
```

EXPLAIN ANALYZE:

```text
-> Filter: ((emprestimo.data_emprestimo >= DATE'2010-03-01') and (emprestimo.data_emprestimo < DATE'2010-04-01'))  (cost=10.6 rows=48) (actual time=0.0169..0.0242 rows=48 loops=1)
    -> Covering index range scan on emprestimo using idx_emprestimo_data over ('2010-03-01' <= data_emprestimo < '2010-04-01')  (cost=10.6 rows=48) (actual time=0.0155..0.0192 rows=48 loops=1)

```

Registros retornados: 48.
Tempos de execução e leitura no cliente (ms): [0.578000000132306, 0.5663000001732144, 0.5555999996431638, 0.5924999995841063, 0.6305000006250339].
Mediana (ms): 0.5780.

## Consulta 12

```sql
SELECT id, data_emprestimo, data_prevista FROM emprestimo WHERE leitor_id = 1 AND data_emprestimo >= '2015-01-01' ORDER BY data_emprestimo;
```

EXPLAIN:

```text
{'id': 1, 'select_type': 'SIMPLE', 'table': 'emprestimo', 'partitions': None, 'type': 'range', 'possible_keys': 'idx_emprestimo_data,idx_emprestimo_leitor_data', 'key': 'idx_emprestimo_leitor_data', 'key_len': '7', 'ref': None, 'rows': 445, 'filtered': 100.0, 'Extra': 'Using where; Using index'}
```

EXPLAIN ANALYZE:

```text
-> Filter: ((emprestimo.leitor_id = 1) and (emprestimo.data_emprestimo >= DATE'2015-01-01'))  (cost=90.7 rows=445) (actual time=0.0311..0.112 rows=445 loops=1)
    -> Covering index range scan on emprestimo using idx_emprestimo_leitor_data over (leitor_id = 1 AND '2015-01-01' <= data_emprestimo)  (cost=90.7 rows=445) (actual time=0.0298..0.0812 rows=445 loops=1)

```

Registros retornados: 445.
Tempos de execução e leitura no cliente (ms): [2.771800000118674, 2.9499000002033426, 3.03520000034041, 3.1824999996388215, 2.925899999354442].
Mediana (ms): 2.9499.

## Consulta 13

```sql
SELECT id, data_devolucao, multa FROM emprestimo WHERE data_devolucao >= '2010-03-01' AND data_devolucao < '2010-04-01';
```

EXPLAIN:

```text
{'id': 1, 'select_type': 'SIMPLE', 'table': 'emprestimo', 'partitions': None, 'type': 'range', 'possible_keys': 'idx_emprestimo_devolucao', 'key': 'idx_emprestimo_devolucao', 'key_len': '4', 'ref': None, 'rows': 45, 'filtered': 100.0, 'Extra': 'Using where; Using index'}
```

EXPLAIN ANALYZE:

```text
-> Filter: ((emprestimo.data_devolucao >= DATE'2010-03-01') and (emprestimo.data_devolucao < DATE'2010-04-01'))  (cost=10 rows=45) (actual time=0.0184..0.0261 rows=45 loops=1)
    -> Covering index range scan on emprestimo using idx_emprestimo_devolucao over ('2010-03-01' <= data_devolucao < '2010-04-01')  (cost=10 rows=45) (actual time=0.0169..0.0216 rows=45 loops=1)

```

Registros retornados: 45.
Tempos de execução e leitura no cliente (ms): [0.7922000004327856, 1.0596000001896755, 0.7181999999374966, 0.5640999997922336, 0.4702000005636364].
Mediana (ms): 0.7182.
