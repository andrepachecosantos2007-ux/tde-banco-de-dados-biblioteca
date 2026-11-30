# Otimização das consultas

## Como fizemos a comparação

Os tempos foram medidos em 29/11/2026, no MySQL 8.0.46, usando InnoDB e o banco de teste na porta 3307. A tabela tinha 10.002 empréstimos. Usamos as consultas 11, 12 e 13 de `sql/07_consultas.sql`.

Nos testes iniciais, executamos os scripts 01 a 06 e usamos um script Python de apoio para guardar as medições. Depois criamos os índices de `08_indices.sql` e medimos de novo. Esse apoio ficou guardado localmente e não faz parte da entrega. Para repetir a comparação direto no MySQL ou no Workbench, use `sql/10_explain.sql` antes e depois do script 08. Os dados eram os mesmos nas duas medições. As consultas já tinham sido executadas antes, então parte dos dados podia estar no cache do MySQL. Não foi um teste com cache vazio.

Guardamos o EXPLAIN, o EXPLAIN ANALYZE e o tempo de cinco execuções de cada consulta, lendo todos os resultados pelo Python. A tabela usa a mediana: colocamos os cinco tempos em ordem e pegamos o do meio. Esse tempo também inclui a comunicação com o banco e a leitura dos resultados pelo Python. Por isso, ele não é igual ao tempo interno mostrado pelo EXPLAIN ANALYZE.

O EXPLAIN mostra uma estimativa de quantas linhas o banco vai ler. O EXPLAIN ANALYZE executa a consulta e mostra quantas foram lidas de verdade. Por isso, pode aparecer uma estimativa de 9.777 linhas mesmo com 10.002 na tabela. Os dados continuam lá; a estimativa é que não precisa ser exata.

## Comparação

| Consulta | Etapa | Acesso | Linhas estimadas no acesso | Linhas lidas de verdade no acesso | Tempo mediano no cliente (ms) |
| --- | --- | --- | ---: | ---: | ---: |
| 11: empréstimos de março de 2010 | Antes | ALL | 9.777 | 10.002 | 2,2291 |
| 11: empréstimos de março de 2010 | Depois | range | 48 | 48 | 0,5780 |
| 12: histórico recente do leitor 1 | Antes | ref | 2.509 | 2.509 | 4,6301 |
| 12: histórico recente do leitor 1 | Depois | range | 445 | 445 | 2,9499 |
| 13: devoluções de março de 2010 | Antes | ALL | 9.777 | 10.002 | 2,1692 |
| 13: devoluções de março de 2010 | Depois | range | 45 | 45 | 0,7182 |

Na consulta 12, o banco já usava o índice da FK do leitor. Mesmo assim, precisava ler todo o histórico desse leitor e depois ordenar os resultados. Com o índice composto, ele passou a buscar pelo leitor e pelo período, já na ordem da data.

Os três índices de empréstimo são índices de cobertura para essas consultas. Isso quer dizer que o banco encontra no índice os campos de que precisa, sem buscar a linha completa de novo. No InnoDB, os índices secundários também guardam a chave primária, então o `id` já está disponível. Depois da criação, o EXPLAIN mostrou `Using index`.

Em outra máquina, os tempos podem mudar. O que dá para conferir nos planos é que o banco passou a ler menos registros e usou os índices nas três consultas.

## Índices em cinco tabelas

| Tabela | Índice e campos | Justificativa |
| --- | --- | --- |
| emprestimo | idx_emprestimo_data(data_emprestimo, data_prevista) | A data do empréstimo vem primeiro para buscar pelo período. A data prevista também fica no índice porque aparece no resultado da consulta 11. |
| emprestimo | idx_emprestimo_leitor_data(leitor_id, data_emprestimo, data_prevista) | Primeiro procura o leitor, depois filtra e ordena pela data. A data prevista completa os campos usados pela consulta 12. |
| emprestimo | idx_emprestimo_devolucao(data_devolucao, multa) | Busca pelo período da devolução e já guarda a multa mostrada na consulta 13. |
| livro | idx_livro_titulo(titulo) | Ajuda a ordenar por título e pode ser usado em buscas pelo começo do título, como `LIKE 'Contos%'`. |
| leitor | idx_leitor_nome(nome) | Pode ajudar a buscar pelo começo do nome e a ordenar os leitores. O UNIQUE do e-mail continua separado. |
| autor | idx_autor_nome(nome) | Pode ajudar a encontrar autores pelo começo do nome. O nome pode se repetir. |
| reserva | idx_reserva_situacao_data(situacao, data_reserva) | Primeiro separa pela situação, depois ajuda a ordenar as reservas ativas pela data. |

São sete índices novos em cinco tabelas. Nas tabelas pequenas, o MySQL pode preferir ler tudo, porque às vezes isso dá menos trabalho. Não medimos ganho nelas. A comparação da tabela acima foi feita no histórico de empréstimos.

Os índices ocupam espaço e também precisam ser atualizados quando os dados mudam. Por isso, escolhemos os campos usados nas buscas e ordenações, em vez de criar índice em toda coluna. As PKs, os UNIQUEs e os índices das FKs já existiam antes dessa etapa.

## Evidências

- [EXPLAIN e tempos antes](evidencias/explain_antes.md).
- [EXPLAIN e tempos depois](evidencias/explain_depois.md).
- [Resultado das 13 consultas](evidencias/consultas.txt).

Para repetir a comparação do começo, crie o banco com os scripts 01 a 06 e faça a primeira medição antes de rodar o 08. Se os índices já estiverem criados, essa execução não serve como resultado de antes.

Na repetição pelo arquivo 10, guarde os tempos do EXPLAIN ANALYZE e identifique que são tempos internos do banco. A tabela acima mantém os tempos originais medidos pelo cliente Python. São métodos diferentes; não troque um pelo outro sem atualizar a explicação.
