#!/bin/bash

# Script de Deploy do Evolution API no Kubernetes
# Baseado no padrão do setup do Chatwoot

set -e

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}=== Deploy Evolution API no Kubernetes ===${NC}"
echo ""

# Verificar se kubectl está disponível
if ! command -v kubectl &> /dev/null; then
    echo -e "${YELLOW}❌ kubectl não encontrado!${NC}"
    exit 1
fi

echo -e "${YELLOW}1. Aplicando namespace...${NC}"
kubectl apply -f 01-namespace.yaml

echo -e "${YELLOW}2. Aplicando secrets...${NC}"
kubectl apply -f 02-secrets.yaml

echo -e "${YELLOW}3. Aplicando configmap...${NC}"
kubectl apply -f 03-configmap.yaml

echo -e "${YELLOW}4. Aplicando PostgreSQL...${NC}"
kubectl apply -f 04-postgres.yaml

echo -e "${YELLOW}5. Aguardando PostgreSQL ficar pronto...${NC}"
kubectl wait --for=condition=ready pod -l app=postgres -n evolution-api --timeout=300s

echo -e "${YELLOW}6. Aplicando Redis...${NC}"
kubectl apply -f 05-redis.yaml

echo -e "${YELLOW}7. Aguardando Redis ficar pronto...${NC}"
kubectl wait --for=condition=ready pod -l app=redis -n evolution-api --timeout=120s

echo -e "${YELLOW}8. Aplicando Evolution API...${NC}"
kubectl apply -f 06-evolution.yaml

echo -e "${YELLOW}9. Aguardando Evolution API ficar pronto...${NC}"
kubectl wait --for=condition=ready pod -l app=evolution-api -n evolution-api --timeout=300s

echo -e "${YELLOW}10. Aplicando Ingress...${NC}"
kubectl apply -f 07-ingress.yaml

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Deploy Concluído com Sucesso!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${BLUE}📍 URLs de Acesso:${NC}"
echo "   • Evolution API (NodePort): http://195.35.19.73:30800"
echo "   • Evolution API (HTTPS): https://evolution.agentesintegrados.com"
echo "   • API Key: EvolutionAPI2025SecureKey!"
echo ""
echo -e "${BLUE}📋 Comandos Úteis:${NC}"
echo "   • Ver pods: kubectl get pods -n evolution-api"
echo "   • Ver logs: kubectl logs -n evolution-api -l app=evolution-api -f"
echo "   • Reiniciar: kubectl rollout restart deployment/evolution-api -n evolution-api"
echo ""
echo -e "${YELLOW}⚠️ Importante:${NC}"
echo "   • Adicione no DNS: evolution.agentesintegrados.com → 195.35.19.73"
echo "   • Aguarde 1-2 minutos para certificado SSL ser emitido"
echo "   • Abra a porta 30800 no firewall se necessário"
echo ""