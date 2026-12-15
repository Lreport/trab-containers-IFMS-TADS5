# Trabalho 1 — Redes e comunicação

O Nginx e o `cliente-a` compartilham a `rede-a`. O `cliente-b` está na `rede-b`. As duas redes usam o driver `bridge`. A porta HTTP do Nginx fica interna ao Docker.

| Origem | Destino | Resultado esperado |
| --- | --- | --- |
| `cliente-a` na `rede-a` | Nginx na `rede-a` | HTTP 200 |
| `cliente-b` na `rede-b` | Mesmo IP e porta do Nginx | Conexão recusada ou tempo limite |

## Executar no PowerShell

Com o Docker Desktop aberto no modo de containers Linux, execute a partir da pasta `trabalho-01-redes`.

```powershell
docker compose up --build --wait
docker compose ps
.\demonstrar.ps1
```

O `Dockerfile` parte da imagem do Nginx e inclui a página do exercício. O `compose.yaml` cria as duas redes e conecta os três containers. O script consulta o IP interno do servidor no momento do teste e usa esse mesmo endereço nos dois clientes. Assim, o resultado independe da resolução de nomes do Docker.

Para ver a página pelo nome do serviço na rede A, execute `docker compose exec -T cliente-a curl http://servidor/`.

Para encerrar a demonstração e remover os containers e redes do exercício, execute `docker compose down`.
