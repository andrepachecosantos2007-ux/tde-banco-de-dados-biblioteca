from db import chamar_procedure, consultar


def listar():
    return consultar('SELECT id, nome, nacionalidade FROM autor ORDER BY id')


def inserir(nome, nacionalidade):
    chamar_procedure('sp_salvar_autor', ('inserir', 0, nome, nacionalidade))


def alterar(codigo, nome, nacionalidade):
    chamar_procedure('sp_salvar_autor', ('alterar', codigo, nome, nacionalidade))


def excluir(codigo):
    chamar_procedure('sp_salvar_autor', ('excluir', codigo, '', ''))
