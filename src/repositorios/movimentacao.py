from db import chamar_procedure, consultar


def listar_exemplares():
    return consultar('''SELECT ex.id, ex.codigo, l.titulo, ex.situacao
                        FROM exemplar ex JOIN livro l ON l.id = ex.livro_id
                        ORDER BY ex.id''')


def listar_emprestimos():
    return consultar('SELECT * FROM vw_emprestimos_abertos ORDER BY id')


def listar_reservas():
    return consultar('SELECT * FROM vw_reservas_ativas ORDER BY data_reserva, id')


def listar_catalogo():
    return consultar('SELECT * FROM vw_catalogo ORDER BY titulo')


def emprestar(leitor, exemplar, prazo):
    chamar_procedure('sp_emprestar', (leitor, exemplar, prazo))


def devolver(emprestimo):
    chamar_procedure('sp_devolver', (emprestimo,))


def reservar(leitor, livro):
    chamar_procedure('sp_reservar', (leitor, livro))


def cancelar_reserva(codigo):
    chamar_procedure('sp_cancelar_reserva', (codigo,))
