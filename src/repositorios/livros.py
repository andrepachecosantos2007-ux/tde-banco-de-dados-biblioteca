from db import chamar_procedure, consultar


def listar():
    return consultar('''SELECT id, titulo, isbn, ano_publicacao, categoria_id, editora_id
                        FROM livro ORDER BY id''')


def listar_categorias():
    return consultar('SELECT id, nome FROM categoria ORDER BY id')


def listar_editoras():
    return consultar('SELECT id, nome FROM editora ORDER BY id')


def inserir(titulo, isbn, ano, categoria, editora):
    chamar_procedure('sp_salvar_livro', ('inserir', 0, titulo, isbn, ano, categoria, editora))


def alterar(codigo, titulo, isbn, ano, categoria, editora):
    chamar_procedure('sp_salvar_livro', ('alterar', codigo, titulo, isbn, ano, categoria, editora))


def excluir(codigo):
    chamar_procedure('sp_salvar_livro', ('excluir', codigo, '', '', 2000, 0, 0))
