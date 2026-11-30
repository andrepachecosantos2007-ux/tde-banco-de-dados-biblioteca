from datetime import date

from mysql.connector import Error

from repositorios import autores, leitores, livros, movimentacao


def ler_texto(mensagem, limite):
    while True:
        valor = input(mensagem).strip()
        if valor and len(valor) <= limite:
            return valor
        print(f'Preencha de 1 a {limite} caracteres.')


def ler_numero(mensagem):
    while True:
        try:
            numero = int(input(mensagem))
            if numero > 0:
                return numero
        except ValueError:
            pass
        print('Digite um número inteiro maior que zero.')


def ler_data():
    while True:
        try:
            prazo = date.fromisoformat(input('Data prevista (AAAA-MM-DD): ').strip())
            if prazo >= date.today():
                return prazo
        except ValueError:
            pass
        print('Digite uma data válida, de hoje em diante.')


def mostrar(registros):
    if not registros:
        print('Nenhum registro encontrado.')
    for registro in registros:
        primeira_coluna = True
        for campo in registro:
            if not primeira_coluna:
                print(' | ', end='')
            print(f'{campo}: {registro[campo]}', end='')
            primeira_coluna = False
        print()


def confirmar_exclusao():
    return input('Confirma a exclusão? (s/n): ').strip().lower() == 's'


def cadastrar_autor(opcao):
    if opcao == '1':
        mostrar(autores.listar())
    elif opcao in ('2', '3'):
        codigo = 0
        if opcao == '3':
            codigo = ler_numero('Código do autor: ')
        nome = ler_texto('Nome: ', 120)
        pais = ler_texto('Nacionalidade: ', 60)
        if opcao == '2':
            autores.inserir(nome, pais)
        else:
            autores.alterar(codigo, nome, pais)
        print('Autor salvo.')
    elif opcao == '4':
        codigo = ler_numero('Código do autor: ')
        if confirmar_exclusao():
            autores.excluir(codigo)
            print('Autor excluído.')
    else:
        print('Opção inválida.')


def cadastrar_leitor(opcao):
    if opcao == '1':
        mostrar(leitores.listar())
    elif opcao in ('2', '3'):
        codigo = 0
        if opcao == '3':
            codigo = ler_numero('Código do leitor: ')
        nome = ler_texto('Nome: ', 120)
        email = ler_texto('E-mail: ', 150)
        while '@' not in email or '.' not in email.split('@')[-1]:
            print('Confira o e-mail informado.')
            email = ler_texto('E-mail: ', 150)
        telefone = input('Telefone (opcional): ').strip() or None
        if telefone is not None and len(telefone) > 20:
            print('O telefone deve ter até 20 caracteres.')
            return
        resposta = input('Leitor ativo? (s/n): ').strip().lower()
        if resposta not in ('s', 'n'):
            print('Responda s ou n. O cadastro não foi salvo.')
            return
        ativo = resposta == 's'
        if opcao == '2':
            leitores.inserir(nome, email, telefone, ativo)
        else:
            leitores.alterar(codigo, nome, email, telefone, ativo)
        print('Leitor salvo.')
    elif opcao == '4':
        codigo = ler_numero('Código do leitor: ')
        if confirmar_exclusao():
            leitores.excluir(codigo)
            print('Leitor excluído.')
    else:
        print('Opção inválida.')


def cadastrar_livro(opcao):
    if opcao == '1':
        mostrar(livros.listar())
    elif opcao in ('2', '3'):
        codigo = 0
        if opcao == '3':
            codigo = ler_numero('Código do livro: ')
        titulo = ler_texto('Título: ', 180)
        isbn = ler_texto('ISBN (13 dígitos, sem hífens): ', 13)
        if len(isbn) != 13 or not isbn.isascii() or not isbn.isdigit():
            print('O ISBN precisa ter 13 dígitos. O cadastro não foi salvo.')
            return
        ano = ler_numero('Ano de publicação: ')
        if ano < 1450 or ano > 2100:
            print('O ano deve estar entre 1450 e 2100.')
            return
        print('Categorias:')
        mostrar(livros.listar_categorias())
        categoria = ler_numero('Código da categoria: ')
        print('Editoras:')
        mostrar(livros.listar_editoras())
        editora = ler_numero('Código da editora: ')
        if opcao == '2':
            livros.inserir(titulo, isbn, ano, categoria, editora)
        else:
            livros.alterar(codigo, titulo, isbn, ano, categoria, editora)
        print('Livro salvo.')
    elif opcao == '4':
        codigo = ler_numero('Código do livro: ')
        if confirmar_exclusao():
            livros.excluir(codigo)
            print('Livro excluído.')
    else:
        print('Opção inválida.')


def menu_cadastro(tipo):
    while True:
        print(f'\nCadastro de {tipo}')
        print('1. Consultar\n2. Inserir\n3. Alterar\n4. Excluir\n0. Voltar')
        opcao = input('Opção: ').strip()
        if opcao == '0':
            return
        try:
            if tipo == 'autores':
                cadastrar_autor(opcao)
            elif tipo == 'livros':
                cadastrar_livro(opcao)
            else:
                cadastrar_leitor(opcao)
        except Error as erro:
            mostrar_erro(erro)


def menu_movimentacao():
    while True:
        print('\nMovimentação')
        print('1. Ver exemplares\n2. Ver empréstimos abertos\n3. Emprestar')
        print('4. Devolver\n5. Ver reservas\n6. Reservar\n7. Cancelar reserva\n0. Voltar')
        opcao = input('Opção: ').strip()
        try:
            if opcao == '0':
                return
            elif opcao == '1':
                mostrar(movimentacao.listar_exemplares())
            elif opcao == '2':
                mostrar(movimentacao.listar_emprestimos())
            elif opcao == '3':
                leitor = ler_numero('Código do leitor: ')
                exemplar = ler_numero('Código do exemplar: ')
                movimentacao.emprestar(leitor, exemplar, ler_data())
                print('Empréstimo registrado.')
            elif opcao == '4':
                movimentacao.devolver(ler_numero('Código do empréstimo: '))
                print('Devolução registrada. A multa foi calculada pelo banco.')
            elif opcao == '5':
                mostrar(movimentacao.listar_reservas())
            elif opcao == '6':
                leitor = ler_numero('Código do leitor: ')
                livro = ler_numero('Código do livro: ')
                movimentacao.reservar(leitor, livro)
                print('Reserva registrada. Ela não bloqueia o empréstimo de um exemplar.')
            elif opcao == '7':
                movimentacao.cancelar_reserva(ler_numero('Código da reserva: '))
                print('Reserva cancelada.')
            else:
                print('Opção inválida.')
        except Error as erro:
            mostrar_erro(erro)


def mostrar_erro(erro):
    if erro.errno == 1062:
        print('Esse dado já está cadastrado. E-mail, ISBN e outros campos únicos não podem se repetir.')
    elif erro.errno == 1451:
        print('Não é possível excluir: existem outros registros ligados a este cadastro.')
    elif erro.errno == 1452:
        print('Um dos códigos relacionados não existe. Confira os cadastros.')
    elif erro.errno in (1045, 1049, 2003, 2005):
        print('Não foi possível conectar. Confira o MySQL e as configurações do .env.')
    elif erro.errno == 1644:
        print(erro.msg)
    elif erro.errno in (1048, 1406, 3819):
        print('Confira os campos. Algum dado está fora das regras do banco.')
    else:
        print(f'Não foi possível concluir a operação. Código do erro: {erro.errno}.')


def main():
    while True:
        print('\nBiblioteca')
        print('1. Autores\n2. Livros\n3. Leitores\n4. Empréstimos e reservas\n5. Catálogo\n0. Sair')
        opcao = input('Opção: ').strip()
        try:
            if opcao == '0':
                print('Programa encerrado.')
                return
            elif opcao == '1':
                menu_cadastro('autores')
            elif opcao == '2':
                menu_cadastro('livros')
            elif opcao == '3':
                menu_cadastro('leitores')
            elif opcao == '4':
                menu_movimentacao()
            elif opcao == '5':
                mostrar(movimentacao.listar_catalogo())
            else:
                print('Opção inválida.')
        except Error as erro:
            mostrar_erro(erro)


if __name__ == '__main__':
    try:
        main()
    except (KeyboardInterrupt, EOFError):
        print('\nPrograma encerrado.')
    except ValueError:
        print('Confira se DB_PORT no .env contém um número válido.')
