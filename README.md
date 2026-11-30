# Biblioteca

Este é o nosso projeto de Banco de Dados com Python. É um sistema de biblioteca em que dá para cadastrar autores, livros e leitores, fazer empréstimos, registrar devoluções e reservar livros. Tudo funciona por um menu no terminal.

## Situação do repositório

Esta é a parte inicial do projeto que estou organizando. A estrutura do banco, a carga, a segurança, os índices e os documentos estão nesta versão. Os arquivos de Python e os demais SQL ainda serão enviados pelos responsáveis e integrados por Pull Request.

O projeto completo foi testado na cópia local, com os resultados guardados em docs/evidencias. Esta versão do repositório só ficará pronta para instalar quando as outras partes forem integradas. A base foi preparada com ajuda de IA; cada contribuição deve registrar o trabalho realmente realizado.

## Equipe

| Integrante | Matrícula | E-mail |
| --- | --- | --- |
| André Pachêco Dos Santos | 25198953 | andrepacheco.santos@cest.edu.br |
| Cristhian Alves Rezende | 25199795 | cristhian.arezende@cest.edu.br |
| Isaías Ferreira de Souza | 25193616 | isais.fsouza@cest.edu.br |

## Divisão de responsabilidades

Eu fiquei responsável pela estrutura do banco, pela carga de dados, pela segurança, pelos índices e pela organização do projeto. O Cris ficou responsável pelo desenvolvimento do código em Python, incluindo a conexão, o menu e os cadastros. O Isaías ficou responsável pelas views, procedures, funções, trigger, consultas e testes SQL.

## O que o sistema faz

- Insere, consulta, altera e exclui autores, livros e leitores.
- Mostra o catálogo e os exemplares disponíveis.
- Empresta um exemplar disponível para um leitor ativo.
- Registra devolução e calcula multa de R$ 1,50 por dia de atraso.
- Registra e cancela reservas de interesse em livros.

A reserva serve para registrar o interesse do leitor no livro. Ela não segura uma cópia nem cria uma fila. As categorias, editoras, ligações entre livros e autores e os exemplares ficam nos scripts SQL. Dá para cadastrar um livro antes de cadastrar suas cópias, mas ele só pode ser emprestado depois que tiver um exemplar. O sistema calcula a multa, mas não registra o pagamento.

## Tecnologias

- MySQL 8.0 ou superior, com InnoDB.
- Python 3.10 ou superior.
- mysql-connector-python e python-dotenv, nas versões de `requirements.txt`.
- Git/GitHub para organizar o código e as contribuições.

No meu terminal, o Python instalado é o 3.11.9. Os testes com apoio do assistente rodaram com Python 3.12.14 e MySQL 8.0.46, com o mesmo código e as bibliotecas da lista acima. O código também usa recursos que já existem no Python 3.10.

## Modelo de dados

![DER conceitual da biblioteca](docs/DER_conceitual.png)

O banco tem nove tabelas. Um livro pode ter vários autores, e um autor pode ter vários livros. Por isso, usamos `livro_autor` para ligar os dois e guardar a ordem dos autores em cada livro. Essa é a relação N:N.

- [Modelo lógico e físico](docs/modelo_logico.md).
- [Dicionário, regras e justificativas da 3FN](docs/dicionario_dados.md).
- [Diagrama lógico e físico com os tipos dos campos](docs/DER.png).
- [DER conceitual editável em SVG](docs/DER_conceitual.svg).
- [Modelo lógico e físico editável em SVG](docs/DER.svg).

## Instalar

Para instalar em outra máquina, tenha Python 3.10 ou superior e MySQL 8.0 ou superior. Confira se o servidor MySQL está rodando. O Workbench é uma opção para executar os SQL e ver as tabelas. O Python roda pelo terminal, que também pode ser o terminal do VS Code.

### 1. Instalar as bibliotecas do Python

Abra o terminal na pasta do projeto e rode:

```powershell
python --version
python -m pip install -r requirements.txt
```

### 2. Criar o banco no MySQL

Abra uma conexão no Workbench com uma conta que possa criar banco, funções, triggers, usuários e role. Normalmente essa conta é root. Depois da instalação, o programa usa a própria conta, `biblioteca_app`.

Abra e execute os arquivos abaixo, um de cada vez, na ordem:

1. `sql/01_esquema.sql` cria o banco e as nove tabelas.
2. `sql/02_carga_dados.sql` coloca os dados de exemplo, incluindo 10.002 empréstimos.
3. `sql/03_views.sql` cria as três views.
4. `sql/04_rotinas.sql` cria as funções e as procedures.
5. `sql/05_triggers.sql` cria o trigger da multa.
6. `sql/06_seguranca.sql` cria as contas, a role e as permissões.

Antes de executar o arquivo 06, troque `TROQUE_PELA_SENHA_ADMIN` e `TROQUE_PELA_SENHA_APP` por duas senhas próprias. Faça isso numa cópia local ou no editor do Workbench, sem salvar senhas reais por cima do arquivo que vai para o GitHub. Use senhas fortes, com pelo menos 12 caracteres, letras, números e símbolo.

Os nomes das contas são `biblioteca_admin` e `biblioteca_app`, ambas com host localhost. Se elas já existirem, o IF NOT EXISTS não troca as senhas. Nesse caso, confira as contas existentes antes de continuar. O script 01 também não apaga um banco já criado.

Depois, rode `sql/07_consultas.sql` para ver as consultas. Antes de criar os índices, execute `sql/10_explain.sql` e guarde os resultados. Rode `sql/08_indices.sql` e repita o 10 para comparar. O número 10 identifica um arquivo de teste, por isso ele é executado antes e depois do 08. O arquivo 09 também é só para testes, não para a instalação.

Se preferir o terminal do MySQL, abra o cliente na pasta do projeto e use SOURCE:

```sql
SOURCE sql/01_esquema.sql;
SOURCE sql/02_carga_dados.sql;
SOURCE sql/03_views.sql;
SOURCE sql/04_rotinas.sql;
SOURCE sql/05_triggers.sql;
```

Para o script 06, execute uma cópia com suas senhas. Depois rode:

```sql
SOURCE sql/07_consultas.sql;
SOURCE sql/10_explain.sql;
SOURCE sql/08_indices.sql;
SOURCE sql/10_explain.sql;
```

No Workbench, use Abrir script SQL e execute cada arquivo. SOURCE é um comando do cliente de terminal MySQL. Os scripts 01 a 08 bastam para criar o banco completo. Os arquivos 09 e 10 ajudam a mostrar os testes pedidos pelo professor.

Se der erro no meio, confira qual comando falhou antes de repetir. O MySQL pode já ter criado parte das tabelas ou das rotinas. Para começar do zero, use um servidor de teste vazio ou remova somente os dados deste projeto depois de conferir se há algo que precisa guardar.

### 3. Configurar a aplicação

```powershell
Copy-Item .env.example .env
```

Preencha o `.env`:

```dotenv
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=biblioteca_tde
DB_USER=biblioteca_app
DB_PASSWORD=senha_da_aplicacao_definida_na_instalacao
```

Coloque a porta do seu MySQL e a senha que você escolheu para a aplicação. O usuário do `.env` deve ser `biblioteca_app`, nunca root. Se a senha tiver espaços ou `#`, coloque o valor entre aspas. Esse arquivo fica só na máquina e está no `.gitignore` para não ir para o GitHub.

### 4. Executar

```powershell
python src/main.py
```

No menu, digite 1 para autores, 2 para livros, 3 para leitores, 4 para empréstimos e reservas, 5 para catálogo e 0 para sair. Antes de alterar ou excluir um cadastro, consulte a lista para ver o código dele.

## Consultas e índices

No arquivo `sql/07_consultas.sql`, estão as 13 consultas com número e comentário explicando o que cada uma responde. Elas usam JOIN de quatro tabelas, GROUP BY com HAVING, subconsulta, CTE, função de janela e as duas funções criadas no banco.

Para comparar as consultas, rode `sql/10_explain.sql` antes de criar os índices e guarde os resultados do EXPLAIN e do EXPLAIN ANALYZE. Depois rode o script 08 e repita o 10. Compare o tipo de acesso, as linhas lidas, o índice usado e o tempo mostrado pelo banco.

Os resultados da comparação já feita estão em `docs/evidencias/explain_antes.md` e `explain_depois.md`. Eles foram obtidos com apoio de um script Python nos testes iniciais. Para repetir pelo Workbench, use o arquivo 10 e guarde a nova saída separadamente. O tempo interno do EXPLAIN ANALYZE não é o mesmo tempo medido pelo Python. Se atualizar a tabela de [otimizacao.md](docs/otimizacao.md), explique como os novos tempos foram medidos.

Criamos sete índices em cinco tabelas. Nas três consultas medidas, o banco passou a ler menos registros depois dos índices. O documento explica quais números são estimativas, quais são leituras reais e quais são os tempos medidos pelo Python.

## Segurança e transações

`biblioteca_admin` é a conta que administra o banco do projeto. Já `biblioteca_app` usa a role `biblioteca_operador`, que reúne as permissões do programa. Ela pode consultar as tabelas e views usadas pelo menu e chamar as sete procedures. Não pode dar INSERT, UPDATE ou DELETE direto nas tabelas.

No empréstimo, precisamos registrar quem pegou o livro e mudar a situação da cópia. A procedure `sp_emprestar` faz as duas coisas na mesma transação. Se uma parte der erro, o ROLLBACK desfaz as mudanças. Se tudo der certo, o COMMIT confirma. A `sp_devolver` segue a mesma ideia na devolução. O `FOR UPDATE` bloqueia a cópia durante a operação para ela não ser emprestada duas vezes ao mesmo tempo.

A consulta 04 e o trigger de devolução usam `fn_dias_atraso` e `fn_calcular_multa`. O Python não chama essas funções diretamente, então a conta da aplicação não precisa dessa permissão.

## Verificar o funcionamento

O teste pode ser feito pelo próprio menu:

1. Em autores, cadastre um autor de teste, consulte o código, altere o nome e exclua esse mesmo cadastro.
2. Repita as quatro operações em leitores e livros. Use dados de exemplo que possam ser excluídos depois.
3. Em empréstimos e reservas, consulte os exemplares e escolha uma cópia disponível e um leitor ativo.
4. Faça o empréstimo, confira se aparece na lista e tente emprestar a mesma cópia novamente. O programa precisa recusar a segunda tentativa.
5. Devolva pelo código do empréstimo e confira se a cópia ficou disponível.
6. Teste uma reserva e seu cancelamento. Tentar fazer duas reservas ativas do mesmo livro para o mesmo leitor precisa dar erro.

Para conferir as restrições do banco, conecte como administrador e abra `sql/09_testes_integridade.sql`. Rode cada tentativa separadamente. As quatro precisam dar erro. Guarde as mensagens do MySQL como evidência.

Para conferir as permissões, abra outra conexão no Workbench com `biblioteca_app`. Uma consulta como `SELECT * FROM biblioteca_tde.vw_catalogo;` precisa funcionar. Já `INSERT INTO biblioteca_tde.autor (nome) VALUES ('Teste de permissão');` precisa ser recusado. O teste de INSERT não deve criar um autor.

Confira também `SHOW GRANTS FOR 'biblioteca_app'@'localhost';` com a conta administradora. Conectado como aplicação, use `SELECT CURRENT_USER(), CURRENT_ROLE();` para ver a conta e a role em uso.

Os testes automatizados usados pelo assistente ficaram como apoio local, fora dos arquivos da entrega. Os resultados reais foram mantidos em [verificacao_banco.txt](docs/evidencias/verificacao_banco.txt), [verificacao_atual.txt](docs/evidencias/verificacao_atual.txt) e no [relatório dos testes](docs/validacao.md). Esse relatório também explica os testes de COMMIT, ROLLBACK e da multa.

## Organização

```text
docs/              DER, dicionário, modelo, otimização e evidências
sql/               scripts numerados de criação, carga, recursos e índices
src/db.py          conexão e operações comuns de acesso ao banco
src/repositorios/  chamadas SQL dos cadastros e movimentações
src/main.py        entrada de dados e menus
sql/09_*           tentativas inválidas para testar as restrições
sql/10_*           EXPLAIN das três consultas para comparar os índices
```

## Apresentação e entrega

O projeto pode ser aberto no VS Code ou em outro editor. Para executar o sistema, siga a instalação deste README e rode `python src/main.py`. Para ver as tabelas e executar os SQL, use o Workbench ou o cliente de terminal MySQL.

Cada pessoa precisa fazer a própria postagem com o link do repositório da equipe e um comprovante de que o professor consegue acessar. Se o repositório for privado, adicione `thiagonelson@gmail.com` e confira o acesso. As contribuições reais dos integrantes, as branches, os Pull Requests e as tarefas também precisam ficar no GitHub.

O prazo informado é 02/12/2026. Antes de postar, confira o horário e as orientações do canal da disciplina. Esta pasta reúne os arquivos do projeto; ela não substitui a entrega do link e do comprovante de acesso.
