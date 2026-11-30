from db import chamar_procedure, consultar


def listar():
    return consultar('SELECT id, nome, email, telefone, ativo FROM leitor ORDER BY id')


def inserir(nome, email, telefone, ativo):
    chamar_procedure('sp_salvar_leitor', ('inserir', 0, nome, email, telefone, ativo))


def alterar(codigo, nome, email, telefone, ativo):
    chamar_procedure('sp_salvar_leitor', ('alterar', codigo, nome, email, telefone, ativo))


def excluir(codigo):
    chamar_procedure('sp_salvar_leitor', ('excluir', codigo, '', '', None, True))
