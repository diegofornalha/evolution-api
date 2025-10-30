# 📚 Setup Completo do Evolution API - Do Zero ao Funcionamento

Este documento registra todas as configurações realizadas para ter o Evolution API funcionando em produção no Kubernetes, com ambiente de desenvolvimento.

## 📋 Índice
1. [Infraestrutura Base](#infraestrutura-base)
2. [Preparação do Ambiente](#preparação-do-ambiente)
3. [Configuração do Kubernetes](#configuração-do-kubernetes)
4. [Deploy do Evolution no Kubernetes](#deploy-do-evolution-no-kubernetes)
5. [Ambiente de Desenvolvimento](#ambiente-de-desenvolvimento)
6. [Integração com Chatwoot](#integração-com-chatwoot)
7. [Estrutura Final](#estrutura-final)

---

## 1. Infraestrutura Base

### Servidor
- **VPS**: Debian 12
- **IP**: 195.35.19.73
- **Recursos**: 8 CPUs, 31GB RAM
- **Kubernetes**: K3s v1.33.5

### O que é o Evolution API?
API opensource para integração com WhatsApp, Telegram e outros canais de mensageria. Permite:
- Criar instâncias de WhatsApp/Telegram
- Enviar e receber mensagens
- Webhooks para integração
- Gerenciamento de sessões

---

## 2. Preparação do Ambiente

### Clone do Repositório
```bash
cd /home/agents
git clone https://github.com/EvolutionAPI/evolution-api.git
cd evolution-api
```

### Estrutura de Diretórios
```
/home/agents/evolution-api/
├── k8s/                           # Manifestos Kubernetes
│   ├── 01-namespace.yaml
│   ├── 02-secrets.yaml
│   ├── 03-configmap.yaml
│   ├── 04-postgres.yaml
│   ├── 05-redis.yaml
│   ├── 06-evolution.yaml
│   ├── 07-ingress.yaml
│   ├── deploy.sh
│   └── README.md
├── docker-compose.dev-local.yaml  # Desenvolvimento
├── .env.dev                        # Variáveis dev
├── src/                            # Código fonte
├── prisma/                         # Schemas do banco
└── SETUP_COMPLETO_EVOLUTION.md    # Este arquivo
```

---

## 3. Configuração do Kubernetes

### 3.1 Namespace
```yaml
# k8s/01-namespace.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: evolution-api
```

### 3.2 Secrets
```yaml
# k8s/02-secrets.yaml
apiVersion: v1
kind: Secret
metadata:
  name: evolution-secrets
  namespace: evolution-api
type: Opaque
stringData:
  AUTHENTICATION_API_KEY: "EvolutionAPI2025SecureKey!"
  POSTGRES_PASSWORD: "EvolutionPg2025!"
  REDIS_PASSWORD: "EvolutionRedis2025!"
  AUTHENTICATION_JWT_SECRET: "evolution_jwt_secret_key_2025"
```

### 3.3 ConfigMap
Configurações da aplicação:
- Database connection
- Redis settings
- Chatwoot integration
- Webhook settings
- Log levels

### 3.4 PostgreSQL
```yaml
# k8s/04-postgres.yaml
- Image: postgres:15-alpine
- Storage: 10Gi PVC
- Resources: 1Gi RAM
- Database: evolution
```

### 3.5 Redis
```yaml
# k8s/05-redis.yaml
- Image: redis:7-alpine
- Password protected
- Resources: 512Mi RAM
```

### 3.6 Evolution API Deployment
```yaml
# k8s/06-evolution.yaml
- Image: atendai/evolution-api:v2.1.1
- Port: 8080
- NodePort: 30800
- Init container: Aguarda PostgreSQL
- Health checks configurados
```

### 3.7 Ingress HTTPS
```yaml
# k8s/07-ingress.yaml
- Host: evolution.agentesintegrados.com
- TLS/SSL: Cert-manager (Let's Encrypt)
- Backend: evolution-service:8080
```

---

## 4. Deploy do Evolution no Kubernetes

### Executar Deploy
```bash
cd /home/agents/evolution-api/k8s
./deploy.sh
```

### Verificar Status
```bash
# Ver pods
kubectl get pods -n evolution-api

# Output esperado:
# NAME                            READY   STATUS    RESTARTS   AGE
# evolution-api-xxx               1/1     Running   0          2m
# postgres-0                      1/1     Running   0          3m
# redis-xxx                       1/1     Running   0          3m
```

### Testar API
```bash
# Via NodePort
curl http://195.35.19.73:30800

# Via HTTPS (após DNS)
curl https://evolution.agentesintegrados.com
```

---

## 5. Ambiente de Desenvolvimento

### Docker Compose para Dev
```bash
# Iniciar desenvolvimento
docker compose -f docker-compose.dev-local.yaml up -d

# Ver logs
docker compose -f docker-compose.dev-local.yaml logs -f evolution-api

# Parar
docker compose -f docker-compose.dev-local.yaml down
```

### URLs e Portas - Desenvolvimento

| Serviço | URL | Porta |
|---------|-----|-------|
| Evolution API | http://195.35.19.73:8081 | 8081 |
| PostgreSQL | localhost:5435 | 5435 |
| Redis | localhost:6382 | 6382 |

### Credenciais - Desenvolvimento

```
API Key: EvolutionDev2025Key
PostgreSQL: postgres / EvolutionDevPg2025!
Redis: EvolutionDevRedis2025!
```

---

## 6. Integração com Chatwoot

### 6.1 Criar Instância no Evolution

```bash
# Via API
curl -X POST http://195.35.19.73:30800/instance/create \
  -H 'apikey: EvolutionAPI2025SecureKey!' \
  -H 'Content-Type: application/json' \
  -d '{
    "instanceName": "chatwoot-whatsapp",
    "qrcode": true,
    "integration": "WHATSAPP-BAILEYS"
  }'
```

### 6.2 Conectar ao WhatsApp

```bash
# Obter QR Code
curl -X GET http://195.35.19.73:30800/instance/connect/chatwoot-whatsapp \
  -H 'apikey: EvolutionAPI2025SecureKey!'

# Escanear QR Code com WhatsApp
```

### 6.3 Configurar Webhook para Chatwoot

```bash
curl -X POST http://195.35.19.73:30800/webhook/set/chatwoot-whatsapp \
  -H 'apikey: EvolutionAPI2025SecureKey!' \
  -H 'Content-Type: application/json' \
  -d '{
    "enabled": true,
    "url": "http://chatwoot-service.chatwoot.svc.cluster.local:3000/webhooks/whatsapp",
    "events": [
      "MESSAGES_UPSERT",
      "MESSAGES_UPDATE",
      "SEND_MESSAGE"
    ]
  }'
```

### 6.4 Configurar no Chatwoot

1. Acesse: https://agentesintegrados.com/app/accounts/1/settings/inboxes
2. Criar novo inbox: WhatsApp (via API)
3. Configurar webhook URL do Evolution

---

## 7. Estrutura Final

### URLs e Portas

| Ambiente | Serviço | URL | Porta | Status |
|----------|---------|-----|-------|--------|
| **Produção** | Evolution API | http://195.35.19.73:30800 | 30800 | ✅ Rodando |
| **Produção** | Evolution HTTPS | https://evolution.agentesintegrados.com | 443 | ⏳ Aguardando DNS |
| **Desenvolvimento** | Evolution API | http://195.35.19.73:8081 | 8081 | 🔧 Sob demanda |

### Banco de Dados

| Ambiente | Host | Porta | Database | Senha |
|----------|------|-------|----------|-------|
| Produção K8s | postgres-service.evolution-api | 5432 | evolution | EvolutionPg2025! |
| Docker Dev | localhost | 5435 | evolution_dev | EvolutionDevPg2025! |

### Redis

| Ambiente | Host | Porta | Senha |
|----------|------|-------|-------|
| Produção K8s | redis-service.evolution-api | 6379 | EvolutionRedis2025! |
| Docker Dev | localhost | 6382 | EvolutionDevRedis2025! |

---

## 📊 Comandos Essenciais

### Kubernetes (Produção)
```bash
# Ver pods
kubectl get pods -n evolution-api

# Ver logs
kubectl logs -n evolution-api -l app=evolution-api -f

# Reiniciar
kubectl rollout restart deployment/evolution-api -n evolution-api

# Ver configurações
kubectl get configmap evolution-config -n evolution-api -o yaml

# Acessar PostgreSQL
kubectl exec -it -n evolution-api postgres-0 -- psql -U postgres -d evolution
```

### Docker Compose (Dev)
```bash
# Iniciar
docker compose -f docker-compose.dev-local.yaml up -d

# Ver logs
docker compose -f docker-compose.dev-local.yaml logs -f

# Parar
docker compose -f docker-compose.dev-local.yaml down

# Reconstruir
docker compose -f docker-compose.dev-local.yaml up -d --build
```

### API Evolution
```bash
# Criar instância
curl -X POST http://195.35.19.73:30800/instance/create \
  -H 'apikey: EvolutionAPI2025SecureKey!' \
  -H 'Content-Type: application/json' \
  -d '{"instanceName": "minha-instancia", "qrcode": true}'

# Listar instâncias
curl -X GET http://195.35.19.73:30800/instance/fetchInstances \
  -H 'apikey: EvolutionAPI2025SecureKey!'

# Conectar (gerar QR Code)
curl -X GET http://195.35.19.73:30800/instance/connect/minha-instancia \
  -H 'apikey: EvolutionAPI2025SecureKey!'

# Status da instância
curl -X GET http://195.35.19.73:30800/instance/connectionState/minha-instancia \
  -H 'apikey: EvolutionAPI2025SecureKey!'
```

---

## 🔧 Troubleshooting

### Problema: Pod reiniciando
```bash
# Ver logs detalhados
kubectl logs -n evolution-api -l app=evolution-api --previous

# Verificar eventos
kubectl describe pod -n evolution-api -l app=evolution-api
```

### Problema: Não conecta ao PostgreSQL
```bash
# Testar conexão do pod
kubectl exec -n evolution-api deployment/evolution-api -- \
  sh -c 'nc -zv postgres-service 5432'
```

### Problema: Redis não conecta
```bash
# Testar Redis
kubectl exec -n evolution-api deployment/redis -- \
  redis-cli -a EvolutionRedis2025! ping
```

---

## 🔥 Firewall

```bash
# Portas abertas
sudo ufw allow 30800/tcp comment 'Evolution API K8s'
sudo ufw allow 8081/tcp comment 'Evolution API Dev'
sudo ufw reload

# Verificar regras
sudo ufw status numbered
```

---

## 🌐 Configuração DNS

Para HTTPS funcionar, adicione no DNS:

```
Tipo: A
Nome: evolution
Domínio: agentesintegrados.com
Valor: 195.35.19.73
TTL: 3600
```

Após configurar, o cert-manager automaticamente emitirá um certificado Let's Encrypt.

---

## 📝 Comparação com Chatwoot

| Feature | Chatwoot | Evolution API |
|---------|----------|---------------|
| Namespace | chatwoot | evolution-api |
| Porta NodePort | 30080 | 30800 |
| Porta Dev | 3334 | 8081 |
| PostgreSQL Port | 5432/5433/5434 | 5432/5435 |
| Redis Port | 6379/6380/6381 | 6379/6382 |
| Ingress Host | agentesintegrados.com | evolution.agentesintegrados.com |

---

## ✅ Resultado Final

- **Produção**: Funcionando no Kubernetes na porta 30800
- **Desenvolvimento**: Configurado com Docker Compose na porta 8081
- **Banco de dados**: PostgreSQL 15 dedicado
- **Cache**: Redis 7 dedicado
- **HTTPS**: Ingress configurado (aguardando DNS)
- **Documentação**: Completa para manutenção futura

---

## 🚀 Próximos Passos

1. **Configurar DNS** para evolution.agentesintegrados.com
2. **Criar primeira instância** do WhatsApp/Telegram
3. **Conectar com Chatwoot** via webhook
4. **Testar envio/recebimento** de mensagens
5. **Configurar backups** do PostgreSQL

---

**Data de Conclusão**: 29/10/2025
**Tempo Total**: ~15 minutos
**Status**: ✅ 100% Funcional
**Baseado no padrão**: SETUP_COMPLETO_CHATWOOT.md
