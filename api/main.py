from fastapi import FastAPI
from pydantic import BaseModel
import pymysql
import time

app = FastAPI()


class Tarefa(BaseModel):
    titulo: str


def conectar():
    for tentativa in range(30):
        try:
            return pymysql.connect(
                host="db",
                user="admin",
                password="senha123",
                database="tarefas",
                cursorclass=pymysql.cursors.DictCursor
            )
        except Exception:
            time.sleep(2)

    raise Exception("Erro ao conectar no MySQL")


@app.get("/api/tarefas")
def listar_tarefas():
    conexao = conectar()

    with conexao:
        with conexao.cursor() as cursor:
            cursor.execute("SELECT id, titulo FROM tarefas ORDER BY id")
            return cursor.fetchall()


@app.post("/api/tarefas")
def adicionar_tarefa(tarefa: Tarefa):
    conexao = conectar()

    with conexao:
        with conexao.cursor() as cursor:
            cursor.execute("INSERT INTO tarefas (titulo) VALUES (%s)", (tarefa.titulo,))
            conexao.commit()
            novo_id = cursor.lastrowid

    return {"id": novo_id, "titulo": tarefa.titulo}
