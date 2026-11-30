# Dicionário de dados da biblioteca

## Regras do sistema

- Um livro é uma obra do catálogo. Um exemplar é uma cópia física dessa obra.
- Cada empréstimo liga um leitor a uma cópia do livro.
- Um exemplar disponível pode ser emprestado a um leitor ativo.
- A data prevista e a data de devolução não podem ser anteriores ao dia em que o livro foi emprestado.
- Empréstimo e devolução alteram duas tabelas dentro de uma transação.
- Cada dia de atraso gera R$ 1,50 de multa. O trigger salva o valor quando o livro é devolvido. Antes disso, a consulta mostra quanto seria a multa naquele dia.
- O sistema calcula a multa para a demonstração, mas não tem caixa, pagamento ou bloqueio por dívida.
- A reserva mostra que o leitor tem interesse em um livro. Ela não fica ligada a uma cópia, não dá prioridade e não impede outro empréstimo. O leitor pode cancelar e reservar de novo, mas não pode ter duas reservas ativas do mesmo livro.
- As procedures verificam disponibilidade e impedem nova devolução do mesmo empréstimo.
- Um leitor pode ser desativado sem perder o histórico. Leitor inativo não faz novo empréstimo ou reserva.
- Pelo menu, dá para cadastrar, consultar, alterar e excluir autores, livros e leitores. Isso é o CRUD. Categorias, editoras, autoria e exemplares ficam nos scripts SQL. O professor não pediu CRUD de todas as tabelas.
- Dá para cadastrar um livro antes de ligar os autores e cadastrar as cópias. Para fazer um empréstimo desse livro, o administrador precisa cadastrar pelo menos um exemplar no banco.
- Apenas a conta administradora pode escrever diretamente nas tabelas. A aplicação usa SELECT e EXECUTE nas procedures autorizadas.

## Como ler as tabelas

PK é a chave que identifica o registro. FK liga esse registro a outra tabela. NN significa NOT NULL, ou seja, o campo precisa ter um valor. UQ significa que o valor não pode se repetir. As tabelas usam InnoDB e o banco usa utf8mb4.

Em todas as tabelas, o `id` é INT, PK e AUTO_INCREMENT. A exceção é `livro_autor`, que usa dois campos juntos como chave. Se um campo não tem valor padrão e não aceita NULL, ele precisa ser preenchido.

## categoria

Agrupa livros por assunto.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| nome | VARCHAR(80) | NN, UQ |

3FN: o nome depende só do id da categoria. Não há outro campo não chave do qual ele dependa.

## editora

Guarda a editora da edição cadastrada.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| nome | VARCHAR(100) | NN, UQ |

3FN: cada editora fica em um cadastro próprio e seu nome depende só do id dela.

## autor

Guarda os autores para não repetir os dados deles em cada livro.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| nome | VARCHAR(120) | NN, texto não vazio após TRIM |
| nacionalidade | VARCHAR(60) | NN, DEFAULT 'Não informada' |

3FN: nome e nacionalidade dependem só do id do autor. Dois autores podem ter o mesmo nome sem serem a mesma pessoa.

## livro

Guarda os dados de uma edição do livro no catálogo.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| titulo | VARCHAR(180) | NN, texto não vazio após TRIM |
| isbn | VARCHAR(13) | NN, UQ, exatamente 13 caracteres |
| ano_publicacao | SMALLINT | NN, de 1450 a 2100 |
| categoria_id | INT | NN, FK para categoria.id |
| editora_id | INT | NN, FK para editora.id |

No menu, o ISBN precisa ter 13 dígitos. No banco, conferimos o tamanho e impedimos códigos repetidos. O sistema não calcula o dígito verificador do ISBN. Os códigos usados nos exemplos são fictícios.

3FN: os dados do livro dependem do id dele. Os nomes da categoria e da editora ficam nas tabelas próprias, então não repetimos esses dados no livro. Isso evita dependências transitivas.

## livro_autor

Liga os livros aos autores e resolve a relação N:N. Um livro pode ter vários autores, e um autor pode escrever vários livros.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| livro_id | INT | NN, parte da PK, FK para livro.id |
| autor_id | INT | NN, parte da PK, FK para autor.id |
| ordem_autoria | SMALLINT | NN, DEFAULT 1, maior que zero |

PK: (livro_id, autor_id). UQ: (livro_id, ordem_autoria). A mesma pessoa não pode aparecer duas vezes na obra e dois autores não podem ocupar a mesma posição.

3FN: a ordem de autoria depende do par livro e autor. Ela pertence à participação daquele autor naquele livro, sem repetir o nome do autor ou os dados do livro.

## exemplar

Guarda cada cópia física de um livro que a biblioteca pode emprestar.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| livro_id | INT | NN, FK para livro.id |
| codigo | VARCHAR(20) | NN, UQ, identificação física da cópia |
| situacao | VARCHAR(15) | NN, DEFAULT 'disponivel'; disponivel, emprestado ou inativo |

3FN: o livro, o código e a situação dependem do id do exemplar. Título, ISBN e os outros dados da obra continuam na tabela livro.

Desnormalização: também daria para saber se uma cópia está emprestada olhando os empréstimos abertos. Mesmo assim, guardamos essa situação no exemplar para consultar e bloquear a cópia durante a operação. As procedures mudam as duas tabelas juntas, na mesma transação. A conta do programa não pode mudar essa situação direto na tabela. Se o administrador fizer uma alteração manual, ele precisa manter os dois registros de acordo.

## leitor

Guarda o cadastro das pessoas que usam a biblioteca.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| nome | VARCHAR(120) | NN, texto não vazio após TRIM |
| email | VARCHAR(150) | NN, UQ |
| telefone | VARCHAR(20) | Aceita NULL |
| ativo | BOOLEAN | NN, DEFAULT TRUE, apenas 0 ou 1 |

O menu faz uma conferência simples do e-mail. O MySQL guarda BOOLEAN como TINYINT(1), então usamos CHECK para aceitar só 0 ou 1.

3FN: o nome, os contatos e a indicação de ativo dependem só do id do leitor.

## emprestimo

Guarda quem pegou cada cópia e as datas do empréstimo e da devolução.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| exemplar_id | INT | NN, FK para exemplar.id |
| leitor_id | INT | NN, FK para leitor.id |
| data_emprestimo | DATE | NN |
| data_prevista | DATE | NN, maior ou igual a data_emprestimo |
| data_devolucao | DATE | Aceita NULL enquanto aberto; maior ou igual a data_emprestimo |
| multa | DECIMAL(10,2) | NN, DEFAULT 0.00, não negativa |

3FN: o exemplar, o leitor e as datas pertencem ao empréstimo identificado pelo id. O nome do leitor e o título do livro continuam nas tabelas de cadastro.

Desnormalização: daria para calcular a multa pelas datas e pelo valor por dia, mas guardamos o resultado no empréstimo quando ocorre a devolução. O trigger usa as funções para fazer essa conta. O valor por dia é fixo nesta versão e não temos um histórico de mudanças dessa tarifa.

## reserva

Registra o interesse de um leitor em um livro.

| Coluna | Tipo | Regras |
| --- | --- | --- |
| id | INT | PK, AUTO_INCREMENT |
| livro_id | INT | NN, FK para livro.id |
| leitor_id | INT | NN, FK para leitor.id |
| data_reserva | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP |
| situacao | VARCHAR(12) | NN, DEFAULT 'ativa'; ativa ou cancelada |

3FN: o livro, o leitor, a data e a situação dependem do id da reserva. Os dados do livro e do leitor ficam nas tabelas próprias.

## O que acontece ao excluir um cadastro

| Relacionamento | ON DELETE | Motivo |
| --- | --- | --- |
| livro → categoria | RESTRICT | Não deixar livros sem categoria. |
| livro → editora | RESTRICT | Não deixar livros sem editora. |
| livro_autor → livro | CASCADE | Se o livro for excluído, a ligação dele com o autor também sai. |
| livro_autor → autor | RESTRICT | Conferir os livros ligados ao autor antes de excluir o cadastro dele. |
| exemplar → livro | RESTRICT | Não excluir o livro enquanto ele tiver cópias cadastradas. |
| emprestimo → exemplar | RESTRICT | Não perder o histórico da cópia. |
| emprestimo → leitor | RESTRICT | Não perder o histórico do leitor. |
| reserva → livro | RESTRICT | Não perder o registro de interesse no livro. |
| reserva → leitor | RESTRICT | Não perder o histórico de reservas do leitor. |

O menu não altera os ids. Como não definimos ON UPDATE, fica a regra padrão do MySQL, que impede uma mudança que quebre as referências.

## Carga fictícia

Os dados de exemplo têm quatro categorias, três editoras, quatro autores, seis livros, sete ligações de autoria, doze exemplares e cinco leitores. Também têm 10.000 empréstimos já devolvidos, dois abertos e duas reservas ativas. Os empréstimos antigos são gerados em ciclos de oito dias por cópia, sem emprestar a mesma cópia a duas pessoas no mesmo período.

O leitor 5 começa inativo; os outros quatro participam do histórico. As datas dos dois empréstimos abertos usam o dia de instalação para manter um exemplo atrasado e outro dentro do prazo.

## Modelo lógico e físico

O DER está em [DER.png](DER.png). Abaixo estão as relações entre as tabelas. Os tipos e as regras de cada campo estão nas tabelas deste dicionário e em [01_esquema.sql](../sql/01_esquema.sql).

## Relações

```text
categoria(id PK, nome UQ)
editora(id PK, nome UQ)
autor(id PK, nome, nacionalidade)
livro(id PK, titulo, isbn UQ, ano_publicacao,
      categoria_id FK → categoria.id, editora_id FK → editora.id)
livro_autor(livro_id PK/FK → livro.id, autor_id PK/FK → autor.id,
            ordem_autoria, UQ(livro_id, ordem_autoria))
exemplar(id PK, livro_id FK → livro.id, codigo UQ, situacao)
leitor(id PK, nome, email UQ, telefone, ativo)
emprestimo(id PK, exemplar_id FK → exemplar.id, leitor_id FK → leitor.id,
           data_emprestimo, data_prevista, data_devolucao, multa)
reserva(id PK, livro_id FK → livro.id, leitor_id FK → leitor.id,
        data_reserva, situacao)
```

## Cardinalidades

| Relação | Cardinalidade e obrigatoriedade |
| --- | --- |
| Categoria e livro | Uma categoria tem zero ou muitos livros. Cada livro tem exatamente uma categoria. |
| Editora e livro | Uma editora tem zero ou muitos livros. Cada livro tem exatamente uma editora. |
| Livro e autor | N:N, resolvido por livro_autor. Cada ligação usa um livro e um autor. Um livro ou autor pode ser cadastrado antes de receber essas ligações. |
| Livro e exemplar | Um livro tem zero ou muitos exemplares. Cada exemplar pertence a exatamente um livro. |
| Exemplar e empréstimo | Um exemplar tem zero ou muitos empréstimos ao longo do tempo. Cada empréstimo usa exatamente um exemplar. Pelo programa, só um empréstimo da mesma cópia pode ficar aberto por vez. |
| Leitor e empréstimo | Um leitor tem zero ou muitos empréstimos. Cada empréstimo tem exatamente um leitor. |
| Livro e reserva | Um livro tem zero ou muitas reservas. Cada reserva corresponde a exatamente um livro. |
| Leitor e reserva | Um leitor tem zero ou muitas reservas. Cada reserva tem exatamente um leitor. |

## Por que o banco foi montado assim

- Os ids são números gerados pelo AUTO_INCREMENT. Assim, fica mais fácil escolher um cadastro pelo código no terminal.
- Chave composta em livro_autor impede repetir o autor no mesmo livro.
- UNIQUE impede que e-mail, ISBN e código do exemplar se repitam.
- InnoDB permite usar transações e conferir as ligações entre as tabelas pelas FKs.
- utf8mb4 permite guardar nomes e títulos com acentos.
- DECIMAL(10,2) guarda a multa com duas casas decimais, sem as aproximações que podem aparecer ao usar ponto flutuante.
- NULL em data_devolucao representa empréstimo aberto; telefone é opcional.
- O dicionário explica a normalização de cada tabela e por que guardamos dois dados que também poderiam ser calculados.
- Os índices adicionais estão em [08_indices.sql](../sql/08_indices.sql), separados para dar para medir as consultas antes e depois.
