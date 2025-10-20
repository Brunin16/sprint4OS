# Sprint4OS – Projeto de Sistemas Operacionais

Este projeto implementa um ambiente completo **dentro de um único container Docker**, contendo:

- **NGINX** (porta 80 – reverse proxy)
- **Node.js (API REST)**
- **SQLite** (banco de dados persistente)
- **Shell Script + CRON** (anonimização de dados sensíveis)

---

## Funcionalidades Implementadas

### API com 3 endpoints principais
- **POST /users** → recebe JSON e insere os dados no banco SQLite  
- **GET /users** → retorna todos os usuários cadastrados
- **POST /log** → recebe JSOn e insere o log em um arquivo .log

### Endpoint separado para logs
- **POST /log**  
  Recebe informações em JSON e armazena em:  
  `/var/log/xp_access.log`

### Banco de dados SQLite persistente
- Local do banco dentro do container: `/var/lib/sprint4os/app.db`
- Montado no host em: `./data`

### Anonimização automática de dados PII
- Script `anonymize.sh` em Shell
- Executado automaticamente via **CRON a cada 15 minutos**
- Anonimiza **nome, email, cpf e rg**
- Registra início/fim da execução em:  
  `/var/log/xp_anonymizer.log`

### Usuários específicos no sistema
- `xp_logger` → executa a API e escreve logs
- `xp_anon` → executa o script de anonimização (via cron)

---

## Curls para teste

### Inserir usuario /POST

```bash

curl -s -X POST http://localhost/users \
  -H "Content-Type: application/json" \
  -d '{"nome":"Maria","email":"maria@exemplo.com","cpf":"123.456.789-10","rg":"12.345.678-9"}'
```
### Verificar usuarios /GET

```bash
curl -s http://localhost/users
```

### Inserir Logs /POST

```bash
curl -s -X POST http://localhost/log \
  -H "Content-Type: application/json" \
  -d '{"source":"frontend","level":"info","message":"usuario fez login","meta":{"userId":123}}'
```

---

## Como Executar o Projeto

```bash
docker compose build
docker compose up -d
