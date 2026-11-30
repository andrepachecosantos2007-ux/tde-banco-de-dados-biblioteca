# Sistema de biblioteca

Nosso projeto usa Python e MySQL para cadastrar autores, livros e leitores, fazer empréstimos, registrar devoluções e reservar livros. O programa funciona pelo terminal.

O repositório ainda está sendo montado. Falta integrar os arquivos Python e os SQL separados para os colegas. A instalação abaixo vale para o projeto completo.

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
- [Resultados dos testes](docs/evidencias/versao_simplificada.txt): saídas reais, incluindo as tentativas inválidas.

## Como instalar

É preciso ter MySQL 8.0 ou superior e Python 3.10 ou superior. Na pasta do projeto, rode:

```text
python -m pip install -r requirements.txt
```

No MySQL Workbench, entre com uma conta administradora e execute os scripts de `sql/01_esquema.sql` até `sql/06_seguranca.sql`, nessa ordem. Eles criam as tabelas, os dados, as views, as rotinas, o trigger e as permissões. A carga inclui 10.002 empréstimos.

Antes de executar o 06, substitua `TROQUE_PELA_SENHA_ADMIN` e `TROQUE_PELA_SENHA_APP` por suas senhas no editor do Workbench. Não envie senhas reais para o GitHub. Se essas contas já existirem, o script não troca as senhas delas. Use um banco vazio na primeira instalação: os scripts não apagam uma instalação anterior.

Execute o 07 para ver as consultas. Para comparar os índices, rode o 10 e guarde os resultados, execute o 08 e rode o 10 novamente. O arquivo 09 contém tentativas inválidas e deve ser executado uma tentativa por vez, para conferir os erros.

Copie `.env.example`, renomeie a cópia para `.env` e preencha com os dados do seu MySQL:

```dotenv
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=biblioteca_tde
DB_USER=biblioteca_app
DB_PASSWORD=sua_senha_da_aplicacao
```

Use a senha definida para `biblioteca_app` no script 06. Se tiver `#` ou espaços, coloque a senha entre aspas. O `.env` fica só na máquina. O programa usa essa conta, sem conectar como root.

## Como rodar e testar

```text
python src/main.py
```

No menu, escolha autores, livros ou leitores para cadastrar, consultar, alterar e excluir. Para testar, crie um cadastro de exemplo, altere e exclua esse mesmo registro.

Em empréstimos e reservas, escolha um leitor ativo e um exemplar disponível. Faça o empréstimo, tente emprestar a mesma cópia novamente e confira se o programa recusa. Depois, devolva e confira se ela ficou disponível. Também dá para registrar uma reserva e cancelar.

A multa é de R$ 1,50 por dia de atraso. A reserva registra o interesse no livro, sem separar uma cópia. Categorias, editoras, autores de cada livro e exemplares são organizados pelos scripts SQL.

Os testes locais foram feitos com apoio de IA e as saídas foram preservadas nos arquivos de evidências. Também testei no meu terminal a consulta do catálogo e o cadastro e a exclusão de um autor.
