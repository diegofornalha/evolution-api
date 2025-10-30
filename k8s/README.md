# Evolution API - Kubernetes

Manifestos do Kubernetes para deploy do Evolution API em produção.

## 📋 Arquivos

```
k8s/
├── 01-namespace.yaml    # Namespace evolution-api
├── 02-secrets.yaml      # Secrets (API Key, senhas)
├── 03-configmap.yaml    # Configurações da aplicação
├── 04-postgres.yaml     # PostgreSQL 15
├── 05-redis.yaml        # Redis 7
├── 06-evolution.yaml    # Deployment e Service
├── 07-ingress.yaml      # Ingress com SSL
├── deploy.sh            # Script automatizado de deploy
└── README.md            # Este arquivo
```

## 🚀 Deploy

```bash
cd /home/agents/evolution-api/k8s
./deploy.sh
```

## 📍 URLs

| Serviço | URL | Porta |
|---------|-----|-------|
| Evolution API (NodePort) | http://195.35.19.73:30800 | 30800 |
| Evolution API (HTTPS) | https://evolution.agentesintegrados.com | 443 |
| PostgreSQL (interno) | postgres-service.evolution-api.svc.cluster.local | 5432 |
| Redis (interno) | redis-service.evolution-api.svc.cluster.local | 6379 |

## 🔐 Credenciais

- **API Key**: `EvolutionAPI2025SecureKey!`
- **PostgreSQL**: `postgres/EvolutionPg2025!`
- **Redis**: `EvolutionRedis2025!`

## 📦 Recursos

- **Postgres**: 10Gi storage, 1Gi RAM
- **Redis**: 512Mi RAM
- **Evolution API**: 2Gi RAM, 1 CPU

## 🔧 Comandos Úteis

```bash
# Ver pods
kubectl get pods -n evolution-api

# Ver logs
kubectl logs -n evolution-api -l app=evolution-api -f

# Reiniciar
kubectl rollout restart deployment/evolution-api -n evolution-api

# Acessar PostgreSQL
kubectl exec -it -n evolution-api postgres-0 -- psql -U postgres -d evolution

# Escalar
kubectl scale deployment/evolution-api --replicas=2 -n evolution-api
```

## ⚙️ Configuração DNS

Adicione no seu provedor de DNS:
```
Tipo: A
Nome: evolution
Domínio: agentesintegrados.com
Valor: 195.35.19.73
TTL: 3600
```

## 🔥 Firewall

```bash
sudo ufw allow 30800/tcp comment 'Evolution API K8s'
sudo ufw reload
```
