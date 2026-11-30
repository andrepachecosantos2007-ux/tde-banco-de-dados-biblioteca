# Sistema de biblioteca

Nosso projeto usa Python e MySQL para cadastrar autores, livros e leitores, fazer empréstimos, registrar devoluções e reservar livros. O programa funciona pelo terminal.

Falta o reenvio da pasta `src` para abrir o programa pelo repositório. A parte SQL já foi integrada.

## Equipe

| Nome | Matrícula | E-mail |
| --- | --- | --- |
| André Pachêco Dos Santos | 25198953 | andrepacheco.santos@cest.edu.br |
| Cristhian Alves Rezende | 25199795 | cristhian.arezende@cest.edu.br |
| Isaías Ferreira de Souza | 25193616 | isais.fsouza@cest.edu.br |

Eu fiquei responsável pela estrutura do banco, pela carga de dados, pela segurança, pelos índices e pela organização do projeto. O Cris ficou responsável pelo código em Python, com a conexão, o menu e os cadastros. O Isaías ficou responsável pelas views, procedures, funções, trigger, consultas e testes SQL.

## Banco de dados

![DER da biblioteca](docs/DER.png)

Usamos nove tabelas. A tabela `livro_autor` liga os livros aos autores e guarda a ordem de autoria, resolvendo a relação N:N.

- [Dicionário de dados e modelo lógico/físico](docs/dicionario_dados.md): campos, regras, cardinalidades, 3FN e exclusões.
- [Otimização](docs/otimizacao.md): comparação de três consultas e justificativa dos índices.
- [Resultados dos testes](docs/evidencias/resultados_testes.txt): saídas reais, incluindo as tentativas inválidas.

## Para abrir o projeto

Use MySQL 8.0 ou superior e Python 3.10 ou superior.

1. Abra o MySQL Workbench com uma conta administradora. Execute os arquivos da pasta `sql` do **01 ao 06**, um por vez, na ordem. No arquivo **06**, escolha duas senhas e coloque nos lugares indicados antes de executar.
2. Na pasta do projeto, faça uma cópia de `.env.example` com o nome `.env`. Preencha assim:

```dotenv
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=biblioteca_tde
DB_USER=biblioteca_app
DB_PASSWORD="coloque_a_senha_da_conta_biblioteca_app"
```

Use a senha que escolheu para `biblioteca_app` no arquivo 06. Se o seu MySQL usa outra porta, altere `DB_PORT`. O `.env` fica só no computador.

3. Abra o terminal na pasta do projeto e rode:

```text
python -m pip install -r requirements.txt
python src/main.py
```

Esses passos são para a primeira instalação, em um banco vazio. Se as contas já existirem, o arquivo 06 mantém as senhas anteriores.

## Para testar

No menu, entre em autores, livros ou leitores. Cadastre um registro de teste, consulte, altere e exclua. Em empréstimos e reservas, escolha um leitor ativo e uma cópia disponível. Faça o empréstimo, tente repetir com a mesma cópia e depois registre a devolução.

No Workbench, os outros arquivos servem para:

| Arquivo | O que testar |
| --- | --- |
| `07_consultas.sql` | Executar as consultas do projeto. |
| `09_testes_integridade.sql` | Executar uma tentativa por vez. Os erros são esperados, pois os dados violam as regras. |
| `10_explain.sql` e `08_indices.sql` | Rodar o **10**, guardar o resultado, rodar o **08** e repetir o **10** para comparar antes e depois dos índices. |

A multa é de R$ 1,50 por dia de atraso. A reserva registra o interesse no livro, sem separar uma cópia. Categorias, editoras, autores de cada livro e exemplares são organizados pelos scripts SQL.

Os testes locais foram feitos com apoio de IA e as saídas foram preservadas nos arquivos de evidências. Também testei no meu terminal a consulta do catálogo e o cadastro e a exclusão de um autor.
