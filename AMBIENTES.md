# 🏗️ Ambientes do Evolution API

## 📊 Visão Geral

O Evolution API está rodando em **dois ambientes** separados para diferentes propósitos:

---

## 🐳 **Ambiente 1: DESENVOLVIMENTO/STAGING (Docker Compose)**

### **Configuração:**
```
Porta: 8085
URL: http://195.35.19.73:8085
Manager: http://195.35.19.73:8085/manager/
Containers:
  • evolution_api_20x (atendai/evolution-api:latest)
  • evolution_postgres_20x (postgres:14)
  • evolution_redis_20x (redis:7-alpine)
```

### **Uso Recomendado:**
- ✅ Testar novas funcionalidades
- ✅ Desenvolvimento de integrações
- ✅ Staging antes de produção
- ✅ Testes de API
- ✅ Debug e troubleshooting

### **Vantagens:**
- ⚡ Fácil de reiniciar (`docker-compose restart`)
- 🔧 Fácil de modificar código
- 📝 Logs acessíveis (`docker logs`)
- 🗑️ Pode resetar dados sem medo
- 💻 Ideal para desenvolvimento local

### **Comandos:**

```bash
# Iniciar
cd /home/agents/evolution-api
docker-compose up -d

# Parar
docker-compose down

# Ver logs
docker logs -f evolution_api_20x

# Reiniciar
docker-compose restart evolution-api

# Reset completo (perde dados)
docker-compose down -v
docker-compose up -d

# Atualizar imagem
docker-compose pull
docker-compose up -d
```

### **Configuração:**
- **Arquivo:** `docker-compose.yml` ou `docker-compose.dev.yaml`
- **Env vars:** `.env`
- **Volumes:** `/var/lib/docker/volumes/evolution-api_*`

---

## ☸️ **Ambiente 2: PRODUÇÃO (Kubernetes)**

### **Configuração:**
```
Namespace: evolution-prod
Porta: 30085
URL: http://195.35.19.73:30085
Manager: http://195.35.19.73:30085/manager/

Pods:
  • evolution-api (atendai/evolution-api:latest)
  • postgres-0 (postgres:14)
  • redis (redis:7-alpine)
```

### **Uso Recomendado:**
- ✅ Clientes reais
- ✅ Instâncias WhatsApp de produção
- ✅ Dados importantes
- ✅ Alta disponibilidade
- ✅ Escalabilidade

### **Vantagens:**
- 🔄 Auto-restart em caso de falha
- 📈 Escalável horizontalmente
- 🔒 Secrets gerenciados com segurança
- 💾 Volumes persistentes com backup
- 🚀 Zero downtime updates
- ⏮️ Rollback automático
- 📊 Monitoramento avançado

### **Comandos:**

```bash
# Ver status
kubectl get all -n evolution-prod

# Ver logs
kubectl logs -f -n evolution-prod -l app=evolution-api

# Escalar
kubectl scale deployment evolution-api -n evolution-prod --replicas=2

# Atualizar versão
kubectl set image deployment/evolution-api \
  evolution-api=atendai/evolution-api:v2.3.0 \
  -n evolution-prod

# Rollback
kubectl rollout undo deployment/evolution-api -n evolution-prod

# Reiniciar
kubectl rollout restart deployment/evolution-api -n evolution-prod

# Ver recursos
kubectl top pods -n evolution-prod

# Acessar shell
kubectl exec -it -n evolution-prod deployment/evolution-api -- /bin/bash
```

### **Configuração:**
- **Manifestos:** `/tmp/evolution-k8s/*.yaml`
- **Secrets:** `kubectl get secret evolution-secrets -n evolution-prod`
- **ConfigMap:** `kubectl get configmap evolution-env -n evolution-prod`
- **Volumes:** PersistentVolumeClaims (10Gi postgres, 5Gi instances, 10Gi store)

---

## 🔄 **Workflow de Desenvolvimento → Produção**

### **Fluxo Recomendado:**

```
1. DESENVOLVIMENTO (Docker - 8085)
   ├─ Fazer mudanças no código
   ├─ Testar localmente
   ├─ Debug e ajustes
   └─ Validar funcionalidades
        ↓
2. STAGING (Docker - 8085)
   ├─ Testar com dados reais (cópia)
   ├─ Testes de integração
   └─ Validação final
        ↓
3. BUILD
   ├─ docker build -t evolution-custom:v1.0.0
   └─ docker save | k3s ctr images import
        ↓
4. PRODUÇÃO (Kubernetes - 30085)
   ├─ kubectl set image deployment/evolution-api ...
   ├─ Rolling update (zero downtime)
   └─ Monitorar logs e métricas
```

---

## 📋 **Checklist de Deploy para Produção**

Quando quiser promover uma mudança do Docker para K8s:

- [ ] Testar no Docker (porta 8085)
- [ ] Validar todas as funcionalidades
- [ ] Build da imagem Docker customizada
- [ ] Importar imagem para K3s
- [ ] Atualizar deployment no K8s
- [ ] Aguardar rollout completar
- [ ] Testar na porta 30085
- [ ] Monitorar logs por algumas horas
- [ ] Confirmar estabilidade

---

## 🔧 **Editar Configurações**

### **Docker (Dev/Staging):**
```bash
# Editar variáveis
nano /home/agents/evolution-api/.env

# Reiniciar
docker-compose restart evolution-api
```

### **Kubernetes (Produção):**
```bash
# Editar ConfigMap
kubectl edit configmap evolution-env -n evolution-prod

# Editar Secrets
kubectl edit secret evolution-secrets -n evolution-prod

# Aplicar mudanças (precisa restart)
kubectl rollout restart deployment/evolution-api -n evolution-prod
```

---

## 💾 **Backup e Restore**

### **Backup do Docker (Dev):**
```bash
docker exec evolution_postgres_20x pg_dump \
  -U evo_user_20x evolution_db_20x > /tmp/evolution_dev_backup.sql
```

### **Backup do K8s (Prod):**
```bash
POD=$(kubectl get pod -n evolution-prod -l app=postgres -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n evolution-prod $POD -- pg_dump \
  -U evo_user_20x evolution_db_20x > /tmp/evolution_prod_backup.sql
```

### **Restore Docker → K8s (quando quiser migrar):**
```bash
POD=$(kubectl get pod -n evolution-prod -l app=postgres -o jsonpath='{.items[0].metadata.name}')
kubectl cp /tmp/evolution_dev_backup.sql evolution-prod/$POD:/tmp/backup.sql
kubectl exec -n evolution-prod $POD -- psql -U evo_user_20x -d evolution_db_20x -f /tmp/backup.sql
```

---

## 🌐 **URLs Públicas (Opcional)**

Se quiser expor via domínio:

### **Docker (Dev):**
```
https://dev.agentesintegrados.com → 195.35.19.73:8085
```

### **Kubernetes (Prod):**
```
https://zp.agentesintegrados.com → 195.35.19.73:30085
```

---

## 📊 **Monitoramento**

### **Ver status de ambos:**
```bash
# Docker
docker ps | grep evolution
docker stats evolution_api_20x

# Kubernetes
kubectl get all -n evolution-prod
kubectl top pods -n evolution-prod
```

### **Logs unificados:**
```bash
# Docker
docker logs -f evolution_api_20x

# Kubernetes
kubectl logs -f -n evolution-prod -l app=evolution-api
```

---

## 🎯 **Resumo da Estratégia:**

```
DESENVOLVIMENTO (Docker 8085)
    ↓
Testa, valida, ajusta
    ↓
Promove para →  PRODUÇÃO (Kubernetes 30085)
    ↓
Clientes usam a versão estável
```

---

## 🚀 **Próximos Passos:**

1. ✅ **Ambos rodando** - Docker (8085) + K8s (30085)
2. 🧪 **Testar K8s** - Criar instância, enviar mensagens
3. 🔄 **Migrar dados** - Quando estiver pronto
4. 🌐 **Configurar domínio** - https://zp.agentesintegrados.com
5. 📊 **Monitorar** - Ver qual performa melhor

---

**Documento salvo em:** `/home/agents/evolution-api/AMBIENTES.md`

**Tudo certo! Agora você tem a melhor configuração possível:** Dev no Docker, Prod no Kubernetes! 🎉

Quer configurar mais alguma coisa ou está tudo OK? 🚀