# O que foi testado

## Ambiente

- Data dos testes: 29/11/2026.
- MySQL 8.0.46 em duas instâncias de teste separadas do serviço MySQL80 existente.
- Banco de teste na porta 3307 e segunda instalação em um servidor vazio na porta 3308.
- Python usado pelo assistente: 3.12.14.
- Python do meu terminal: 3.11.9.
- mysql-connector-python 26.10.0 e python-dotenv 1.2.2.

Os testes com apoio do assistente usaram as bibliotecas que instalei. O conector também tem uma parte nativa feita para Python 3.11. Como o Python de teste era o 3.12, ele usou a versão em Python que já vem no próprio driver. Depois, abri o menu no Python 3.11.9 da minha máquina e confirmei a consulta do catálogo e o cadastro e a exclusão de um autor de teste. Não registramos se o driver escolheu a parte nativa ou a implementação em Python nessa execução.

## O que foi executado

1. Scripts 01 a 06 em uma instância nova.
2. Carga com 10.000 empréstimos históricos e dois abertos.
3. CRUD de autores, leitores e livros pelo código real dos repositórios, conectado como biblioteca_app.
4. Tentativas que deram erro por UNIQUE, NOT NULL, FK e CHECK, com os códigos e as mensagens originais guardados.
5. Tentativa de INSERT direto pela aplicação, recusada por falta de privilégio.
6. Empréstimo e devolução com COMMIT, conferindo se as duas tabelas foram atualizadas juntas.
7. Falha de CHECK depois da alteração de exemplar, conferindo o ROLLBACK do empréstimo.
8. Falha simulada no segundo UPDATE da devolução, conferindo o ROLLBACK da primeira alteração. O trigger temporário usado para isso foi removido.
9. Multa de R$ 4,50 para devolução com três dias de atraso.
10. Conferência dos bloqueios para cópia já emprestada, devolução repetida, reserva ativa duplicada e leitor inativo.
11. Listagem das três views, exemplares e navegação do menu em um processo Python real.
12. Execução das 13 consultas SQL.
13. EXPLAIN e EXPLAIN ANALYZE das três consultas de otimização, antes e depois dos sete índices adicionais.
14. Instalação pelo script Python em outro servidor de teste vazio, repetição dos testes e execução dos scripts 07 e 08 pelo instalador.
15. Conferência visual das quatro páginas do enunciado e do DER gerado.

Os resultados dos testes e da segunda instalação estão em [verificacao_banco.txt](evidencias/verificacao_banco.txt) e [reconstrucao.txt](evidencias/reconstrucao.txt). Os planos e tempos estão nos arquivos [antes](evidencias/explain_antes.md) e [depois](evidencias/explain_depois.md).

## O que ainda precisa ficar claro

- A reconstrução aconteceu na mesma máquina, em outra instância, sem reutilizar o banco anterior.
- A apresentação ao vivo para o professor ainda não aconteceu.
- O projeto ainda não foi publicado no GitHub. O login que estava no CLI não funcionou.
- Os dados da equipe estavam pendentes nos testes de 29/11 e foram completados em 30/11/2026.
- Não foram criados commits em nome dos integrantes para simular contribuições.
- As medições são locais e variam conforme máquina, cache e volume de dados.
- O administrador consegue alterar dados direto nas tabelas e precisa respeitar as regras das procedures ao fazer isso. No menu, a conta do programa não tem permissão para fazer essas alterações diretas.

O acesso no GitHub, a apresentação e a postagem individual ainda precisam ser concluídos pela equipe.

## Nova conferência depois da revisão dos textos

Em 29/11/2026, os testes de integração foram executados de novo no banco da porta 3307 e todos passaram. O resultado está em [verificacao_atual.txt](evidencias/verificacao_atual.txt). As saídas anteriores foram mantidas.

Também foi criado `.local/iniciar_banco.py` para ligar o banco de demonstração pelo Python, já que o Windows bloqueou a execução do script PowerShell. As instruções para essa instalação de demonstração ficaram na pasta de desenvolvimento. Também abri o menu no meu terminal e consegui cadastrar e excluir um autor de teste.

## Entrega simplificada em 30/11/2026

A segurança passou a usar CREATE USER diretamente. Os scripts Python de instalação, medição e teste foram guardados em `.local/apoio_tecnico` como apoio do desenvolvimento. Os resultados já obtidos não foram alterados. A entrega usa o menu Python, os SQL e um passo a passo para instalar e testar pelo MySQL ou Workbench. Os arquivos 09 e 10 mostram as tentativas inválidas e os EXPLAIN sem precisar de automação Python.

Essa versão foi criada do zero em outra instância vazia, na porta 3309. Os scripts 01 a 08 executaram, as quatro tentativas do arquivo 09 deram os erros esperados e o arquivo 10 funcionou antes e depois dos índices. O teste interno do backend também passou com a conta restrita. A instância temporária foi encerrada depois da conferência. O resultado está em [versao_simplificada.txt](evidencias/versao_simplificada.txt).
