function carregarTarefas() {
    fetch("/api/tarefas")
        .then(resposta => resposta.json())
        .then(tarefas => {
            const lista = document.getElementById("lista");
            lista.innerHTML = "";

            tarefas.forEach(tarefa => {
                const item = document.createElement("li");
                item.textContent = tarefa.id + " - " + tarefa.titulo;
                lista.appendChild(item);
            });
        })
        .catch(() => {
            alert("Erro ao buscar tarefas no backend");
        });
}

function adicionarTarefa() {
    const campo = document.getElementById("novaTarefa");
    const titulo = campo.value;

    if (titulo === "") {
        alert("Digite uma tarefa");
        return;
    }

    fetch("/api/tarefas", {
        method: "POST",
        headers: {
            "Content-Type": "application/json"
        },
        body: JSON.stringify({ titulo: titulo })
    })
    .then(() => {
        campo.value = "";
        carregarTarefas();
    })
    .catch(() => {
        alert("Erro ao adicionar tarefa");
    });
}

carregarTarefas();
