import os

import mysql.connector
from dotenv import load_dotenv


load_dotenv()


def conectar():
    return mysql.connector.connect(
        host=os.getenv('DB_HOST', '127.0.0.1'),
        port=int(os.getenv('DB_PORT', '3306')),
        database=os.getenv('DB_NAME', 'biblioteca_tde'),
        user=os.getenv('DB_USER', 'biblioteca_app'),
        password=os.getenv('DB_PASSWORD', ''),
        # O empréstimo e a devolução controlam a transação dentro das procedures.
        autocommit=True,
        connection_timeout=5
    )


def consultar(sql, parametros=()):
    conexao = None
    try:
        conexao = conectar()
        cursor = conexao.cursor(dictionary=True)
        cursor.execute(sql, parametros)
        resultados = cursor.fetchall()
        cursor.close()
        return resultados
    finally:
        # Mesmo se a consulta der erro, a conexão é fechada.
        if conexao is not None:
            conexao.close()


def chamar_procedure(nome, parametros):
    conexao = None
    try:
        conexao = conectar()
        cursor = conexao.cursor()
        cursor.callproc(nome, parametros)
        cursor.close()
    finally:
        if conexao is not None:
            conexao.close()
