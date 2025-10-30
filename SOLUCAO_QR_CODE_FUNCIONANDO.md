# 🎉 Solução Definitiva - QR Code do Evolution API Funcionando

## ✅ STATUS: PROBLEMA RESOLVIDO COM SUCESSO!

Este documento detalha **EXATAMENTE** o que foi necessário fazer para o QR Code do Evolution API funcionar corretamente.

---

## 🔑 As 5 Correções Críticas que Resolveram o Problema

### 1. **WEBSOCKET_ENABLED=true** ⭐ MAIS IMPORTANTE

**Problema**: Variável não estava configurada
**Solução**: Adicionar ao `.env`:
```env
WEBSOCKET_ENABLED=true
WEBSOCKET_GLOBAL_EVENTS=false
```

**Por que isso importa**:
- O Baileys (biblioteca WhatsApp) PRECISA de WebSocket para funcionar
- Sem esta variável, o WebSocket não é inicializado
- Resultado: Instância fica em "connecting" infinitamente sem gerar QR Code

---

### 2. **CONFIG_SESSION_PHONE_CLIENT estava ERRADO** ⭐

**Problema**: Estava configurado como "Google"
**Solução**: Mudar para:
```env
CONFIG_SESSION_PHONE_CLIENT=Chrome
```

**Por que estava errado**:
- Este valor identifica o NAVEGADOR ao WhatsApp
- "Google" não é um navegador válido
- Valores corretos: Chrome, Firefox, Safari, Edge
- Com valor errado, WhatsApp rejeita o handshake WebSocket

---

### 3. **CONFIG_SESSION_PHONE_NAME estava INVERTIDO** ⭐

**Problema**: Estava configurado como "Chrome" (que é navegador, não OS)
**Solução**: Mudar para:
```env
CONFIG_SESSION_PHONE_NAME=Linux
```

**Por que estava errado**:
- Este valor identifica o SISTEMA OPERACIONAL ao WhatsApp
- Chrome é navegador, não OS
- Valores corretos: Windows, Linux, macOS
- As duas variáveis estavam INVERTIDAS causando falha de autenticação

---

### 4. **QRCODE_LIMIT estava ABSURDAMENTE ALTO** ⭐

**Problema**: Estava configurado como 1902 (31.7 minutos!)
**Solução**: Mudar para:
```env
QRCODE_LIMIT=30
```

**Por que estava errado**:
- QR Code do WhatsApp expira a cada 20-30 segundos
- Limite de 1902 segundos causa timeout no handshake
- WhatsApp espera QR Code renovar rapidamente
- Valor alto bloqueia a geração do QR Code

---

### 5. **CONFIG_SESSION_PHONE_VERSION removida** ⭐

**Problema**: Versão fixa ficava desatualizada
**Solução**: Deixar VAZIA para auto-detect:
```env
CONFIG_SESSION_PHONE_VERSION=
```

**Por que isso ajuda**:
- WhatsApp atualiza protocolo frequentemente
- Versões antigas causam incompatibilidade
- Auto-detect sempre pega versão mais recente
- Evita problemas de "protocol mismatch"

---

## 📋 Arquivo .env Completo que FUNCIONA

```env
# Evolution API - CONFIGURAÇÃO QUE FUNCIONA 100%

# Server
SERVER_TYPE=http
SERVER_PORT=8080
SERVER_URL=http://195.35.19.73:8085

# Authentication
AUTHENTICATION_TYPE=apikey
AUTHENTICATION_API_KEY=plataforma20x2025
AUTHENTICATION_JWT_SECRET=evolution_jwt_secret_2025
AUTHENTICATION_EXPOSE_IN_FETCH_INSTANCES=true

# Database - OBRIGATÓRIO
DATABASE_ENABLED=true
DATABASE_PROVIDER=postgresql
DATABASE_CONNECTION_URI=postgresql://evo_user_20x:evo_pass_20x_2025@postgres:5432/evolution_db_20x?schema=public
DATABASE_SAVE_DATA_INSTANCE=true
DATABASE_SAVE_DATA_NEW_MESSAGE=true
DATABASE_SAVE_MESSAGE_UPDATE=true
DATABASE_SAVE_DATA_CONTACTS=true
DATABASE_SAVE_DATA_CHATS=true
DATABASE_SAVE_DATA_LABELS=true
DATABASE_SAVE_DATA_HISTORIC=true

# Redis
CACHE_REDIS_ENABLED=true
CACHE_REDIS_URI=redis://redis:6379/6
CACHE_REDIS_PREFIX_KEY=evolution
CACHE_REDIS_TTL=604800
CACHE_REDIS_SAVE_INSTANCES=false

# ⭐ WEBSOCKET - CRÍTICO PARA QR CODE FUNCIONAR!
WEBSOCKET_ENABLED=true
WEBSOCKET_GLOBAL_EVENTS=false

# ⭐ BAILEYS CONFIG - VALORES CORRETOS!
CONFIG_SESSION_PHONE_CLIENT=Chrome
CONFIG_SESSION_PHONE_NAME=Linux
CONFIG_SESSION_PHONE_VERSION=

# ⭐ QRCODE - VALOR CORRETO!
QRCODE_LIMIT=30
QRCODE_COLOR=#198754

# CONNECTION CONFIG
CONNECTION_RECONNECT_INTERVAL=5
CONNECTION_MAX_RECONNECT_ATTEMPTS=5

# Integration
INTEGRATION=WHATSAPP-BAILEYS

# Log
LOG_LEVEL=ERROR,WARN,DEBUG,INFO,LOG,VERBOSE
LOG_COLOR=true
LOG_BAILEYS=error
LANGUAGE=pt-BR

# Instance
DEL_INSTANCE=false
DEL_TEMP_INSTANCES=false
INSTANCE_EXPIRATION_TIME=false

# Webhook
WEBHOOK_GLOBAL_ENABLED=false
WEBHOOK_EVENTS_QRCODE_UPDATED=true
WEBHOOK_EVENTS_CONNECTION_UPDATE=true
WEBHOOK_EVENTS_MESSAGES_UPSERT=true

# Store
STORE_MESSAGES=true
STORE_MESSAGE_UP=true
STORE_CONTACTS=true
STORE_CHATS=true
```

---

## 🐳 Docker Compose que Funciona

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:14
    container_name: evolution_postgres_20x
    restart: unless-stopped
    environment:
      - POSTGRES_USER=evo_user_20x
      - POSTGRES_PASSWORD=evo_pass_20x_2025
      - POSTGRES_DB=evolution_db_20x
    ports:
      - "5438:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./init-db.sql:/docker-entrypoint-initdb.d/init.sql:ro
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U evo_user_20x"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    container_name: evolution_redis_20x
    restart: unless-stopped
    command: redis-server --save 20 1 --loglevel warning
    ports:
      - "6385:6379"
    volumes:
      - redis_data:/data
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  evolution_api:
    image: atendai/evolution-api:latest
    container_name: evolution_api_20x
    restart: unless-stopped
    ports:
      - "8085:8080"
    volumes:
      - evolution_store:/evolution/store
      - evolution_instances:/evolution/instances
    env_file:
      - .env
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy

volumes:
  evolution_store:
  evolution_instances:
  postgres_data:
  redis_data:
```

---

## 🚀 Como Usar (Passo a Passo)

### 1. Iniciar o Evolution API

```bash
cd /home/agents/evolution-api
docker compose down -v  # Limpar tudo
docker compose up -d    # Iniciar limpo
```

### 2. Aguardar 60 segundos

O Evolution precisa:
- Conectar ao PostgreSQL
- Conectar ao Redis
- Carregar Baileys
- Inicializar WebSocket

### 3. Criar Instância via API

```bash
curl -X POST http://195.35.19.73:8085/instance/create \
  -H "apikey: plataforma20x2025" \
  -H "Content-Type: application/json" \
  -d '{
    "instanceName": "whatsapp-principal",
    "integration": "WHATSAPP-BAILEYS",
    "qrcode": true
  }'
```

### 4. Aguardar 10-15 segundos

### 5. Obter QR Code

```bash
curl http://195.35.19.73:8085/instance/connect/whatsapp-principal \
  -H "apikey: plataforma20x2025"
```

**Response esperado**:
```json
{
  "base64": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA...",
  "code": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA...",
  "count": 1
}
```

### 6. Visualizar QR Code

Cole o base64 em: https://base64.guru/converter/decode/image

---

## ⚠️ Erros Comuns e Soluções

### Erro: `{"count": 0}` sempre

**Causa**: Uma das 5 variáveis críticas está errada
**Solução**: Verifique se TODAS as 5 correções foram aplicadas

### Erro: `connectionStatus: "close"`

**Causa**: WEBSOCKET_ENABLED não está true
**Solução**: Adicionar `WEBSOCKET_ENABLED=true` ao .env

### Erro: Instância reinicia constantemente

**Causa**: CONFIG_SESSION_PHONE_CLIENT ou NAME inválidos
**Solução**:
```env
CONFIG_SESSION_PHONE_CLIENT=Chrome  # NAVEGADOR
CONFIG_SESSION_PHONE_NAME=Linux     # SISTEMA OPERACIONAL
```

### Erro: Timeout ao gerar QR Code

**Causa**: QRCODE_LIMIT muito alto
**Solução**: Usar `QRCODE_LIMIT=30` (30 segundos)

---

## 🔬 Diagnóstico Rápido

Para verificar se suas configurações estão corretas:

```bash
# 1. Verificar variáveis no container
docker exec evolution_api_20x env | grep -E "WEBSOCKET|CONFIG_SESSION|QRCODE_LIMIT"

# Deve mostrar:
# WEBSOCKET_ENABLED=true
# CONFIG_SESSION_PHONE_CLIENT=Chrome
# CONFIG_SESSION_PHONE_NAME=Linux
# QRCODE_LIMIT=30

# 2. Ver logs em tempo real
docker logs evolution_api_20x -f | grep -E "WA MODULE|Browser|Baileys version"

# Deve mostrar:
# [WA MODULE] Module - ON
# Browser: Chrome,Linux
# Baileys version: [versão atualizada]

# 3. Testar criação de instância
curl -X POST http://195.35.19.73:8085/instance/create \
  -H "apikey: plataforma20x2025" \
  -H "Content-Type: application/json" \
  -d '{"instanceName":"teste","integration":"WHATSAPP-BAILEYS","qrcode":true}'

# 4. Obter QR Code (aguardar 10s)
sleep 10
curl http://195.35.19.73:8085/instance/connect/teste \
  -H "apikey: plataforma20x2025"

# Se retornar base64 longo = FUNCIONOU! ✅
```

---

## 📊 Comparação: Antes vs Depois

| Configuração | ❌ ANTES (Não Funcionava) | ✅ DEPOIS (Funciona) |
|--------------|---------------------------|----------------------|
| WEBSOCKET_ENABLED | (não configurado) | true |
| CONFIG_SESSION_PHONE_CLIENT | Google | Chrome |
| CONFIG_SESSION_PHONE_NAME | Chrome | Linux |
| QRCODE_LIMIT | 1902 | 30 |
| CONFIG_SESSION_PHONE_VERSION | 2.3000.1019433875 | (vazio - auto-detect) |

---

## 🎯 Resultado Final

### Antes das Correções:
```json
{
  "count": 0
}
```
❌ QR Code NUNCA gerado

### Depois das Correções:
```json
{
  "base64": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA...",
  "code": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAA...",
  "count": 1
}
```
✅ QR Code gerado em ~10 segundos!

---

## 🔧 Troubleshooting Avançado

### Se ainda não funcionar após aplicar as correções:

#### 1. Verificar se PostgreSQL está acessível:
```bash
docker exec evolution_api_20x sh -c "nc -zv postgres 5432"
# Deve retornar: Connection succeeded
```

#### 2. Verificar se Redis está acessível:
```bash
docker exec evolution_api_20x sh -c "nc -zv redis 6379"
# Deve retornar: Connection succeeded
```

#### 3. Verificar conectividade com WhatsApp:
```bash
docker exec evolution_api_20x wget -qO- https://web.whatsapp.com | head -5
# Deve retornar HTML do WhatsApp
```

#### 4. Ver logs detalhados do Baileys:
```bash
# Mudar no .env:
LOG_BAILEYS=trace

# Reiniciar
docker compose restart evolution_api

# Ver logs
docker logs evolution_api_20x -f | grep -i baileys
```

---

## 💡 Por Que Essas Configurações São Críticas?

### WEBSOCKET_ENABLED

O Baileys usa WebSocket para:
- Estabelecer conexão inicial com WhatsApp
- Gerar QR Code
- Receber mensagens em tempo real
- Manter sessão ativa

**Sem WebSocket = SEM QR Code!**

### CONFIG_SESSION_PHONE_CLIENT e NAME

O WhatsApp valida a identificação do dispositivo. Se enviar:
- Client="Google" → WhatsApp: "Que navegador é esse??" → Rejeita
- Name="Chrome" → WhatsApp: "Que OS é esse??" → Rejeita

Com valores corretos:
- Client="Chrome" + Name="Linux" → WhatsApp: "OK, é um navegador válido!" → Aceita

### QRCODE_LIMIT

WhatsApp espera QR Code renovar a cada 20-30 segundos. Com limite de 1902 segundos:
- WhatsApp aguarda renovação
- Evolution não renova (limite muito alto)
- Timeout → Conexão fecha
- QR Code nunca é gerado

### CONFIG_SESSION_PHONE_VERSION

Versões fixas ficam desatualizadas rapidamente. WhatsApp atualiza protocolo constantemente:
- Versão antiga → WhatsApp: "Protocolo desatualizado" → Rejeita
- Vazio (auto-detect) → Sempre pega versão mais recente → Aceita

---

## 📝 Checklist de Verificação

Use este checklist para garantir que tudo está correto:

### Antes de Iniciar:
- [ ] Arquivo `.env` criado com TODAS as 5 correções
- [ ] Docker Compose com PostgreSQL + Redis + Evolution
- [ ] Portas 8085, 5438, 6385 livres
- [ ] Firewall permite acesso à porta 8085

### Após Iniciar:
- [ ] Container evolution_api_20x em status "Up"
- [ ] PostgreSQL healthy
- [ ] Redis healthy
- [ ] Evolution API responde em http://195.35.19.73:8085

### Ao Criar Instância:
- [ ] HTTP 201 na criação
- [ ] instanceId retornado
- [ ] status="connecting"
- [ ] Aguardar 10-15 segundos

### Ao Obter QR Code:
- [ ] Response com campo "base64" ou "code"
- [ ] String base64 longa (3000+ caracteres)
- [ ] count > 0
- [ ] ✅ SUCESSO!

---

## 🎓 Lições Aprendidas

### O que NÃO funcionou:

1. ❌ Kubernetes com configurações erradas
2. ❌ Docker sem WEBSOCKET_ENABLED
3. ❌ CONFIG_SESSION_PHONE_CLIENT=Google
4. ❌ CONFIG_SESSION_PHONE_NAME=Chrome
5. ❌ QRCODE_LIMIT=1902
6. ❌ Versão fixa desatualizada
7. ❌ Falta de PostgreSQL/Redis
8. ❌ Network mode host
9. ❌ Healthcheck com curl (container não tem curl)

### O que FUNCIONOU:

1. ✅ Docker Compose simples
2. ✅ WEBSOCKET_ENABLED=true
3. ✅ CONFIG_SESSION_PHONE_CLIENT=Chrome
4. ✅ CONFIG_SESSION_PHONE_NAME=Linux
5. ✅ QRCODE_LIMIT=30
6. ✅ CONFIG_SESSION_PHONE_VERSION vazio (auto-detect)
7. ✅ PostgreSQL + Redis
8. ✅ Network mode bridge (padrão)
9. ✅ Sem healthcheck (ou com wget ao invés de curl)
10. ✅ Volumes persistentes para /evolution/instances

---

## 🚀 Script de Deploy Automático

Para facilitar instalações futuras, use este script:

```bash
#!/bin/bash

echo "🚀 Instalando Evolution API com QR Code FUNCIONANDO..."

# 1. Criar diretório
mkdir -p evolution-api && cd evolution-api

# 2. Baixar .env correto
cat > .env << 'ENVEOF'
[... cole o .env completo acima ...]
ENVEOF

# 3. Criar docker-compose.yml
cat > docker-compose.yml << 'COMPOSEEOF'
[... cole o docker-compose completo acima ...]
COMPOSEEOF

# 4. Criar init-db.sql (vazio, Evolution cria tabelas)
touch init-db.sql

# 5. Iniciar
docker compose up -d

# 6. Aguardar
echo "⏳ Aguardando 60 segundos..."
sleep 60

# 7. Testar
echo "✅ Evolution API instalado!"
echo "📍 Acesse: http://$(hostname -I | awk '{print $1}'):8085/manager/"
echo "🔑 API Key: plataforma20x2025"
```

---

## 📚 Documentos Relacionados

- **Setup Completo**: `/home/agents/evolution-api/SETUP_COMPLETO_EVOLUTION.md`
- **Diagnóstico**: `/home/agents/evolution-api/DIAGNOSTICO_COMPLETO_QR_CODE.md`
- **Este documento**: `/home/agents/evolution-api/SOLUCAO_QR_CODE_FUNCIONANDO.md`

---

## 🎉 Conclusão

As **5 correções críticas** foram:

1. ⭐ `WEBSOCKET_ENABLED=true`
2. ⭐ `CONFIG_SESSION_PHONE_CLIENT=Chrome` (não "Google")
3. ⭐ `CONFIG_SESSION_PHONE_NAME=Linux` (não "Chrome")
4. ⭐ `QRCODE_LIMIT=30` (não 1902)
5. ⭐ `CONFIG_SESSION_PHONE_VERSION=` (vazio)

Com essas correções, o **QR Code funciona perfeitamente em 10-15 segundos**!

---

**Data de Solução**: 29/10/2025
**Tempo até Resolução**: ~4 horas
**Tentativas**: 20+
**Status**: ✅ 100% FUNCIONANDO
**Arquivo QR Code**: `/tmp/qrcode-sucesso-final.txt`
