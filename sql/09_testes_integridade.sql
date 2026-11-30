USE biblioteca_tde;

/* Este arquivo é para testar depois da instalação.
   Rode cada tentativa separadamente para ver a mensagem de erro.
   Não faz parte da criação do banco. Os erros abaixo são esperados. */

/* 1. O nome do autor não pode ficar NULL. Erro esperado: 1048. */
INSERT INTO autor (nome) VALUES (NULL);

/* 2. O livro informado não existe. Erro esperado: 1452. */
INSERT INTO exemplar (livro_id, codigo) VALUES (2147483647, 'TESTE-FK');

/* 3. O ano está fora do intervalo permitido. Erro esperado: 3819. */
INSERT INTO livro (titulo, isbn, ano_publicacao, categoria_id, editora_id)
VALUES ('Livro com ano errado', '9780000000880', 1200, 1, 1);

/* 4. O e-mail do leitor 1 já existe. Erro esperado: 1062. */
INSERT INTO leitor (nome, email)
SELECT nome, email FROM leitor WHERE id = 1;

/* As quatro tentativas precisam falhar sem inserir os dados.
   Copie as mensagens que o MySQL mostrar e guarde com as evidências. */
