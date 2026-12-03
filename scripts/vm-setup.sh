#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/Bethel-Report/bethel.git"
APP_DIR="$HOME/bethel"

echo "=== Setup da VM para o projeto Bethel ==="

# Instalar Docker se necessário
if ! command -v docker >/dev/null 2>&1; then
  echo "Instalando Docker..."
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker "$USER"
  echo "Docker instalado. Faça logout/login e rode novamente."
  exit 0
fi

# Verificar se Docker está rodando
if ! docker info >/dev/null 2>&1; then
  echo "Docker não está rodando. Iniciando..."
  sudo systemctl start docker
  sudo systemctl enable docker
fi

# Criar rede compartilhada
if ! docker network inspect net1 >/dev/null 2>&1; then
  echo "Criando rede Docker net1..."
  docker network create net1
fi

# Clonar repositório com submodules
if [ ! -d "$APP_DIR/.git" ]; then
  echo "Clonando repositório com submodules..."
  git clone --branch develop --recurse-submodules "$REPO_URL" "$APP_DIR"
else
  echo "Repositório já existe em $APP_DIR"
  cd "$APP_DIR"
  git submodule sync --recursive
  git submodule update --init --recursive
fi

# Criar diretórios necessários
mkdir -p "$APP_DIR/bethel-backend/logs"
mkdir -p "$APP_DIR/bethel-backend/backups"

# Permissões para logs do Postgres
chmod 777 "$APP_DIR/bethel-backend/logs"

echo ""
echo "=== Setup concluído ==="
echo "Próximos passos:"
echo "  1. Crie os arquivos .env em cada serviço (ou configure os secrets no GitHub)"
echo "  2. Gere o certificado SSL:"
echo "     cd $APP_DIR"
echo "     docker compose -f nginx/docker-compose.yml up -d"
echo "     docker compose -f nginx/docker-compose.yml run --rm certbot \\"
echo "       certonly --webroot --webroot-path /var/www/certbot \\"
echo "       -d SEU_DOMINIO.COM --agree-tos -m admin@SEU_DOMINIO.COM"
echo "  3. Atualize SEU_DOMINIO.COM em nginx/nginx.conf"
echo "  4. Suba tudo: docker compose up -d"
