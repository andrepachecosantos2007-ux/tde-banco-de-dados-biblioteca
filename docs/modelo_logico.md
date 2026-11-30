# Modelo lógico e físico

No [DER conceitual](DER_conceitual.png), dá para ver as entidades, os campos, as chaves e as ligações entre elas. No [modelo lógico e físico](DER.png), também aparecem os tipos e tamanhos dos campos, iguais aos de [01_esquema.sql](../sql/01_esquema.sql). Para editar os desenhos, use [DER_conceitual.svg](DER_conceitual.svg) ou [DER.svg](DER.svg). As outras regras estão no [dicionário](dicionario_dados.md).

Os dois diagramas usam caixas simples e números nas pontas das ligações para mostrar as cardinalidades. `(1,1)` indica exatamente um registro do lado marcado; `(0,N)` indica zero ou muitos. Por exemplo, o lado de categoria recebe `(1,1)`, porque cada livro tem uma categoria; o lado de livro recebe `(0,N)`, porque uma categoria pode ter vários livros ou ainda não ter nenhum. Não foram usados símbolos de pé de galinha nas imagens.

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
