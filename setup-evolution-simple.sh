#!/bin/bash

# Setup Simplificado Evolution API
# Baseado no script V3 que funciona 100%

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}=== Setup Evolution API ===${NC}"
echo ""

# 1. Parar tudo que está rodando
echo "🔄 Parando containers existentes..."
docker compose -f docker-compose.production.yaml down 2>/dev/null || true

# 2. Criar docker-compose simplificado
echo "📝 Criando docker-compose.yaml..."

cat > docker-compose.yaml << 'EOFDOCKER'
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    container_name: evolution-postgres
    restart: always
    environment:
      POSTGRES_DB: evolution
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: EvolutionPg2025!
    ports:
      - "5437:5432"
    volumes:
      - evolution_postgres:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    container_name: evolution-redis
    restart: always
    command: redis-server --requirepass EvolutionRedis2025!
    ports:
      - "6384:6379"

  evolution-api:
    image: atendai/evolution-api:latest
    container_name: evolution-api
    restart: always
    ports:
      - "8084:8080"
    env_file:
      - .env
    volumes:
      - evolution_instances:/evolution/instances
      - evolution_store:/evolution/store
    depends_on:
      - postgres
      - redis

volumes:
  evolution_postgres:
  evolution_instances:
  evolution_store:
EOFDOCKER

# 3. Criar .env com TODAS as variáveis críticas
echo "🔐 Criando .env com configurações corretas..."

cat > .env << 'EOFENV'
# Server
SERVER_TYPE=http
SERVER_PORT=8080
SERVER_URL=http://195.35.19.73:8084

# Database
DATABASE_ENABLED=true
DATABASE_PROVIDER=postgresql
DATABASE_CONNECTION_URI=postgresql://postgres:EvolutionPg2025!@postgres:5432/evolution?schema=public
DATABASE_SAVE_DATA_INSTANCE=true
DATABASE_SAVE_DATA_NEW_MESSAGE=true
DATABASE_SAVE_MESSAGE_UPDATE=true
DATABASE_SAVE_DATA_CONTACTS=true
DATABASE_SAVE_DATA_CHATS=true
DATABASE_SAVE_DATA_LABELS=true
DATABASE_SAVE_DATA_HISTORIC=true

# Redis
REDIS_ENABLED=true
REDIS_URI=redis://:EvolutionRedis2025!@redis:6379
REDIS_PREFIX_KEY=evolution

# Cache
CACHE_REDIS_ENABLED=true
CACHE_REDIS_URI=redis://:EvolutionRedis2025!@redis:6379/1
CACHE_REDIS_PREFIX_KEY=evolution
CACHE_REDIS_SAVE_INSTANCES=false

# Authentication
AUTHENTICATION_TYPE=apikey
AUTHENTICATION_API_KEY=plataforma20x2025
AUTHENTICATION_JWT_SECRET=evolution_jwt_secret_2025
AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES=true

# CRÍTICO - Para QR Code funcionar!
INTEGRATION=WHATSAPP-BAILEYS
CONFIG_SESSION_PHONE_VERSION=2.3000.1023204200
CONFIG_SESSION_PHONE_CLIENT=Chrome
CONFIG_SESSION_PHONE_NAME=Linux

# QRCode
QRCODE_LIMIT=30
QRCODE_COLOR=#198754

# Webhook
WEBHOOK_GLOBAL_ENABLED=false

# Chatwoot
CHATWOOT_ENABLED=false

# Log
LOG_LEVEL=ERROR,WARN,DEBUG,INFO
LOG_COLOR=true
LOG_BAILEYS=error
LANGUAGE=pt-BR

# Instance
DEL_INSTANCE=false
STORE_MESSAGES=true
STORE_CONTACTS=true
STORE_CHATS=true
EOFENV

# 4. Iniciar serviços
echo -e "${YELLOW}🚀 Iniciando Evolution API...${NC}"
docker compose up -d

# 5. Aguardar inicialização
echo "⏳ Aguardando API ficar pronta (30 segundos)..."
sleep 30

# 6. Verificar status
echo ""
VERSAO=$(curl -s http://localhost:8084 | grep -oP '"version":"[^"]*"' | cut -d'"' -f4)

echo -e "${GREEN}═══════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Evolution API Instalado!${NC}"
echo -e "${GREEN}═══════════════════════════════════════${NC}"
echo ""
echo "📍 URLs:"
echo "   • Manager: http://195.35.19.73:8084/manager/"
echo "   • API: http://195.35.19.73:8084"
echo "   • Versão: $VERSAO"
echo ""
echo "🔐 Credenciais:"
echo "   • API Key: plataforma20x2025"
echo ""
echo "📱 Próximos Passos:"
echo "   1. Acesse: http://195.35.19.73:8084/manager/"
echo "   2. Clique no '+' para criar instância"
echo "   3. Nome: whatsapp-principal"
echo "   4. QR Code aparecerá automaticamente!"
echo ""
echo "📋 Comandos:"
echo "   • Logs: docker logs evolution-api -f"
echo "   • Parar: docker compose down"
echo "   • Reiniciar: docker compose restart"
echo ""
