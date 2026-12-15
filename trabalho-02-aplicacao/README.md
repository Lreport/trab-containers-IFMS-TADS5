# Trabalho 2 — Biblioteca IFMS em três containers

A [API Biblioteca IFMS da Atividade 3](https://github.com/Lreport/API-biblioteca-IFMS/tree/0edd1e4177595ee11a8b67ee0b7114ae07a5ddd6) já tinha duas aplicações Java 21 com Spring Boot. Esta versão inclui o código das duas APIs e seus testes. O Compose configura a conexão com o PostgreSQL para os containers. Na construção das imagens, os testes Maven usam H2.

## Executar no PowerShell

Com o Docker Desktop no modo de containers Linux, abra a pasta `trabalho-02-aplicacao` e execute os comandos abaixo. A primeira execução precisa de internet para baixar as imagens e dependências.

```powershell
docker compose up -d --build --wait
docker compose ps
.\demonstrar.ps1
```

O Compose aguarda os três serviços ficarem saudáveis. Cada execução do [script de demonstração](demonstrar.ps1) cadastra uma leitora fictícia e um empréstimo do livro 42. O script confere as duas respostas HTTP 201 e consulta os registros pelos IDs gerados. As listagens abaixo exibem os dados em JSON.

| Serviço | Acesso | Responsabilidade |
| --- | --- | --- |
| `leitores` | [Ver leitores](http://127.0.0.1:8080/leitores) | Cadastrar, listar, buscar por ID, atualizar e excluir leitores |
| `emprestimos` | [Ver empréstimos](http://127.0.0.1:8081/emprestimos) | Cadastrar e listar empréstimos com livro, leitor e data |
| `postgres` | `postgres:5432` na rede interna | Armazenar as tabelas `leitor` e `emprestimo` no banco `biblioteca` |

## Demonstrar a persistência

Anote os dois IDs exibidos pelo script. Recrie os containers e consulte os dados com os comandos abaixo.

```powershell
docker compose down
docker compose up -d --wait
Invoke-RestMethod http://127.0.0.1:8080/leitores
Invoke-RestMethod http://127.0.0.1:8081/emprestimos
```

Os mesmos IDs devem aparecer nas consultas. O volume `dados-biblioteca` guarda os arquivos do PostgreSQL entre as execuções. Para encerrar, use `docker compose down`. A opção `-v` também apagaria o volume e seus dados.

## Como explicar a arquitetura

1. O [Dockerfile](Dockerfile) recebe o código de uma API por vez. O Maven compila, testa e empacota cada aplicação. A imagem final leva o Java 21 e o arquivo JAR correspondente.
2. O [Compose](compose.yaml) inicia o PostgreSQL e aguarda o banco aceitar conexões. Depois inicia as duas APIs. Elas encontram o banco pelo nome de serviço `postgres` na rede padrão do projeto. Apenas as portas das APIs ficam publicadas em `127.0.0.1`.
3. O script envia nome e e-mail para `POST /leitores`. Ele usa o ID devolvido como `leitorId` no `POST /emprestimos`. Quem repassa o ID é o cliente. A API de Empréstimos armazena os IDs do leitor e do livro sem consultar outros serviços para validá-los.

O Compose usa uma senha de demonstração local. Para personalizá-la, defina `BIBLIOTECA_SENHA` no arquivo `.env` desta pasta antes da primeira inicialização do volume. O Git ignora esse arquivo.
