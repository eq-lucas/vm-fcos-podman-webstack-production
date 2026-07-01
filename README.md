# fcos-podman-webstack-production

Projeto de infraestrutura automatizada para disponibilização de uma stack web conteinerizada com **Fedora CoreOS**, **Butane/Ignition**, **Podman** e **Systemd**.

A proposta é provisionar uma aplicação web completa no primeiro boot de uma máquina virtual, sem configuração manual posterior. A stack inclui interface web, API e banco de dados, com comunicação entre serviços, persistência de dados e reinicialização automática dos containers.

O projeto segue a ideia de infraestrutura reprodutível: em vez de manter um servidor configurado manualmente, a configuração do ambiente é descrita de forma declarativa e pode ser recriada de maneira padronizada.

## Arquitetura

```text
Navegador -> Nginx -> FastAPI -> MySQL
```

A estrutura é composta por três serviços principais:

- **Web:** Nginx responsável por servir a interface estática e encaminhar as requisições `/api/` para o backend.
- **API:** FastAPI responsável por expor endpoints HTTP para consulta e cadastro de tarefas.
- **Banco de dados:** MySQL inicializado automaticamente com base, tabela, usuário e dados iniciais.

## Tecnologias utilizadas

- Fedora CoreOS
- Butane/Ignition
- Podman
- Systemd
- Nginx
- FastAPI
- MySQL
- Shell Script
- VirtualBox

## O que o projeto entrega

- Provisionamento automatizado no primeiro boot do Fedora CoreOS.
- Configuração declarativa de arquivos, diretórios e unidades Systemd via Butane/Ignition.
- Build local de imagens com Podman a partir de uma imagem base Linux.
- Execução dos containers como serviços gerenciados pelo Systemd.
- Comunicação entre containers por rede customizada do Podman.
- Persistência dos dados do MySQL por volume Podman.
- Recuperação automática dos serviços por política de restart.
- Disponibilização de uma aplicação web integrada com API e banco de dados.

## Estrutura do repositório

```text
.
├── Dockerfile              # Multi-stage build das imagens db, api e web
├── api/
│   ├── main.py             # API FastAPI
│   └── requirements.txt    # Dependências Python
├── db/
│   └── init.sh             # Inicialização do MySQL, base, usuário e dados
├── web/
│   ├── nginx.conf          # Proxy reverso para a API
│   └── build/              # Interface estática
├── config.bu               # Configuração principal do Fedora CoreOS
├── pointer.bu              # Gerado/ajustado pelo script para apontar para o config.ign
├── rodar.sh                # Script auxiliar para gerar Ignition e iniciar a VM
└── README.md
```

## Como executar

### 1. Pré-requisitos

No host, é necessário ter:

- VirtualBox
- `VBoxManage`
- Butane
- Python 3
- `curl`
- Imagem OVA do Fedora CoreOS para VirtualBox

### 2. Configuração opcional de SSH

Por segurança, o repositório não inclui chave SSH pessoal. Caso queira acessar a VM por SSH, adicione sua chave pública no arquivo `config.bu`:

```yaml
passwd:
  users:
    - name: core
      ssh_authorized_keys:
        - ssh-ed25519 SUA_CHAVE_PUBLICA usuario@maquina
```

### 3. Inicialização da VM

Informe o caminho da OVA do Fedora CoreOS e execute o script:

```bash
chmod +x rodar.sh
OVA_PATH=~/Downloads/fedora-coreos-virtualbox.x86_64.ova ./rodar.sh
```

Caso o adaptador host-only ou o IP do host sejam diferentes, ajuste pelas variáveis:

```bash
OVA_PATH=~/Downloads/fedora-coreos-virtualbox.x86_64.ova \
IGNITION_HOST_IP=192.168.56.1 \
HOSTONLY_ADAPTER=vboxnet0 \
./rodar.sh
```

O script executa o fluxo de provisionamento:

1. Gera `config.ign` a partir de `config.bu`.
2. Gera `pointer.ign` apontando para o `config.ign` servido via HTTP local.
3. Sobe um servidor HTTP temporário para entregar o Ignition completo.
4. Importa a OVA do Fedora CoreOS no VirtualBox.
5. Configura a VM com NAT e rede host-only.
6. Injeta o Ignition pointer na VM.
7. Inicia a máquina virtual.

Após o primeiro boot, acesse a aplicação pelo IP da VM na porta `80`:

```text
http://IP_DA_VM/
```

## Validação

### Acesso externo

A aplicação deve carregar pelo navegador a partir do host, utilizando o IP da máquina virtual.

### Integração entre serviços

A interface web deve chamar a API FastAPI, e a API deve consultar o MySQL pela rede interna criada pelo Podman.

### Persistência

Após cadastrar um novo registro, reinicie a VM e verifique se os dados permanecem salvos no banco.

### Recuperação automática

Interrompa um serviço ou container e verifique se o Systemd restabelece o processo automaticamente.

Comandos úteis dentro da VM:

```bash
sudo systemctl status db-cattle.service
sudo systemctl status api-cattle.service
sudo systemctl status web-cattle.service
sudo podman ps
sudo podman network ls
sudo podman volume ls
```

## Observações para produção

Este projeto demonstra uma base automatizada para disponibilização de serviços conteinerizados em ambiente Linux imutável. Para uso em produção real, seria necessário evoluir pontos como gestão de segredos, política de rede, observabilidade, TLS, backup, atualização controlada de imagens e estratégia de alta disponibilidade.

As credenciais presentes no projeto são simples e voltadas para demonstração técnica. Em um cenário real, elas devem ser externalizadas e gerenciadas por mecanismo apropriado de segurança.

## Status

Projeto funcional para demonstração de provisionamento automatizado, containers, persistência, recuperação de serviços e disponibilização de uma stack web com Fedora CoreOS, Podman e Systemd.
