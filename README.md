# HelpDesk Escolar — Infraestrutura com Docker e GitHub Actions

Sistema de Chamados de Suporte Técnico (PHP + MySQL) containerizado, com pipeline
automático que constrói e publica a imagem no Docker Hub.

**Integrantes:** _(preencher)_
**Imagem no Docker Hub:** https://hub.docker.com/r/SEU_USUARIO/helpdesk-escolar

## Estrutura

```
.
├── Dockerfile                    # imagem da aplicação (php:8.3-apache + pdo_mysql)
├── compose.yaml                  # web + MySQL + phpMyAdmin, rede e volume
├── .env.example                  # modelo das variáveis (copie para .env)
├── .github/workflows/docker.yml  # pipeline: build + push no Docker Hub
├── banco/init.sql                # criação da tabela e dados de exemplo
└── site/                         # código da aplicação
```

## Infraestrutura

| Serviço | Imagem | Porta | Função |
|---|---|---|---|
| `web` | construída do `Dockerfile` (php:8.3-apache) | 8080 | Aplicação PHP |
| `db` | mysql:8.0 | — (interna) | Banco de dados |
| `phpmyadmin` | phpmyadmin:latest | 8081 | Administração do banco |

- **Dockerfile:** parte de `php:8.3-apache`, instala `pdo` e `pdo_mysql` e copia `site/` para `/var/www/html`.
- **Rede:** `rede-helpdesk` (bridge personalizada). Os serviços se comunicam pelo nome (`db`).
- **Volume:** `dados-mysql` montado em `/var/lib/mysql`, garantindo a persistência dos dados.
- **Inicialização:** `banco/init.sql` é executado automaticamente na primeira criação do banco.
- **Healthcheck:** `web` e `phpmyadmin` só sobem depois que o MySQL estiver saudável.
- **Segredos:** senhas ficam no `.env` (ignorado pelo Git), nunca no repositório.

## Como executar

Pré-requisitos: Docker e Docker Compose.

```bash
git clone https://github.com/SEU_USUARIO/SEU_REPOSITORIO.git
cd SEU_REPOSITORIO
cp .env.example .env      # edite o .env e defina as senhas
docker compose up -d --build
docker compose ps
```

- Aplicação: http://localhost:8080
- phpMyAdmin: http://localhost:8081 (usuário `helpdesk_user` + `DB_PASSWORD`, ou `root` + `MYSQL_ROOT_PASSWORD`)

Parar: `docker compose down` (os dados são mantidos).
Apagar também os dados: `docker compose down -v`.

> O `init.sql` só roda quando o volume é criado. Após alterá-lo, use `docker compose down -v`.

### Testar a persistência
1. Cadastre um chamado na aplicação.
2. `docker compose down` e depois `docker compose up -d`.
3. O chamado continua na lista.

## Pipeline (GitHub Actions)

Arquivo: `.github/workflows/docker.yml`. A cada `push` na branch `main` (ou execução manual):
1. baixa o código; 2. configura o Buildx; 3. faz login no Docker Hub; 4. constrói a imagem e
publica com as tags `latest` e o hash do commit (`github.sha`).

Secrets necessários (Settings → Secrets and variables → Actions):

| Secret | Valor |
|---|---|
| `DOCKERHUB_USERNAME` | usuário do Docker Hub |
| `DOCKERHUB_TOKEN` | Access Token do Docker Hub (Read & Write) |

Executar a imagem publicada: `docker pull SEU_USUARIO/helpdesk-escolar:latest`
