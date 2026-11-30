# Sistema de biblioteca

Nesse projeto, a gente fez um sistema de biblioteca com Python e MySQL. Pelo menu no terminal, dá para cadastrar autores, livros e leitores, fazer empréstimos, registrar devoluções e reservar livros.

Falta o reenvio da pasta `src` para abrir o programa pelo repositório. A parte SQL já foi integrada.

## Equipe

| Nome | Matrícula | E-mail |
| --- | --- | --- |
| André Pachêco Dos Santos | 25198953 | andrepacheco.santos@cest.edu.br |
| Cristhian Alves Rezende | 25199795 | cristhian.arezende@cest.edu.br |
| Isaías Ferreira de Souza | 25193616 | isais.fsouza@cest.edu.br |

Eu (André) fiquei responsável pela estrutura do banco, pela carga de dados, pela segurança, pelos índices e pela organização do projeto. O Cris ficou responsável pelo código em Python, com a conexão, o menu e os cadastros. O Isaías ficou responsável pelas views, procedures, funções, trigger, consultas e testes SQL.

## Diagrama do Banco de dados

![DER da biblioteca](docs/DER.png)

Nosso banco tem nove tabelas. Como um livro pode ter vários autores e um autor pode ter vários livros, usamos `livro_autor` para ligar os dois. Essa é a relação N:N. Nessa tabela, também guardamos a ordem em que os autores aparecem no livro.

- [Dicionário de dados e modelo lógico/físico](docs/dicionario_dados.md): explica os campos, as regras, as ligações entre as tabelas, a 3FN e o que acontece ao excluir um cadastro.
- [Otimização](docs/otimizacao.md): mostra a comparação de três consultas antes e depois dos índices e explica por que escolhemos esses campos.
- [Resultados dos testes](docs/evidencias/resultados_testes.txt): mostra os resultados e as mensagens de erro dos testes.

## Para abrir o projeto

Para rodar, precisa ter MySQL 8.0 ou mais recente e Python 3.10 ou mais recente.

1. Abra o MySQL Workbench com uma conta administradora. Rode os arquivos da pasta `sql` do **01 ao 06**, um por vez, nessa ordem. Antes de rodar o **06**, troque `TROQUE_PELA_SENHA_ADMIN` e `TROQUE_PELA_SENHA_APP` pelas senhas que escolher para essas contas.
2. Copie o arquivo `.env.example` e renomeie a cópia para `.env`. Deixe assim:

```dotenv
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=biblioteca_tde
DB_USER=biblioteca_app
DB_PASSWORD="coloque_a_senha_da_conta_biblioteca_app"
```

Em `DB_PASSWORD`, coloque a senha que escolheu para `biblioteca_app` no arquivo 06. Se a porta do seu MySQL for diferente de 3306, troque em `DB_PORT`. O `.env` fica só no computador, sem enviar para o GitHub.

3. Abra o terminal na pasta do projeto e rode:

```text
python -m pip install -r requirements.txt
python src/main.py
```

Na primeira vez, use um banco vazio. Se essas contas já existirem no MySQL, o arquivo 06 não troca as senhas delas.

## Para testar

Para conferir os cadastros, entre em autores, livros ou leitores. Crie um cadastro de teste, veja se ele aparece na lista, altere e depois exclua.

Para testar um empréstimo, escolha um leitor ativo e uma cópia disponível. Depois, tente emprestar a mesma cópia de novo. O programa deve recusar. Por último, registre a devolução e confira se a cópia ficou disponível.

Para conferir a parte SQL pelo Workbench:

| Arquivo | O que testar |
| --- | --- |
| `07_consultas.sql` | Executar as consultas do projeto. |
| `09_testes_integridade.sql` | Rode uma tentativa por vez. É para dar erro, porque os dados não seguem as regras do banco. |
| `10_explain.sql` e `08_indices.sql` | Rodar o **10**, guardar o resultado, rodar o **08** e repetir o **10** para comparar antes e depois dos índices. |

A multa é de R$ 1,50 por dia de atraso. A reserva só registra que o leitor tem interesse no livro, sem guardar uma cópia para ele. Os cadastros de categorias, editoras e exemplares, junto das ligações entre livros e autores, ficam nos arquivos SQL.
