#!/usr/bin/env python3
"""
Script para criar instância WhatsApp e obter QR Code remotamente
"""

import requests
import json
import time
import base64
import sys

API_URL = "http://195.35.19.73:30800"
API_KEY = "EvolutionAPI2025SecureKey!"

headers = {
    "apikey": API_KEY,
    "Content-Type": "application/json"
}

def criar_instancia(nome_instancia):
    """Cria uma nova instância WhatsApp"""
    url = f"{API_URL}/instance/create"
    payload = {
        "instanceName": nome_instancia,
        "qrcode": True,
        "integration": "WHATSAPP-BAILEYS"
    }

    response = requests.post(url, headers=headers, json=payload)
    print(f"📱 Criando instância: {nome_instancia}")
    print(f"Status: {response.status_code}")

    if response.status_code == 201:
        print("✅ Instância criada com sucesso!")
        return response.json()
    else:
        print(f"❌ Erro: {response.text}")
        return None

def obter_qrcode(nome_instancia, tentativas=10):
    """Obtém o QR Code da instância"""
    url = f"{API_URL}/instance/connect/{nome_instancia}"

    print(f"\n🔍 Obtendo QR Code...")

    for i in range(tentativas):
        try:
            response = requests.get(url, headers=headers)

            if response.status_code == 200:
                data = response.json()

                if 'code' in data or 'base64' in data or 'qrcode' in data:
                    print(f"✅ QR Code obtido!")
                    print(f"\n{'='*60}")
                    print("QR CODE (cole este código para visualizar):")
                    print(f"{'='*60}")

                    # Tentar obter o base64
                    qr_base64 = data.get('base64') or data.get('code') or data.get('qrcode', {}).get('base64')

                    if qr_base64:
                        print(qr_base64)
                        print(f"\n{'='*60}")
                        print("Para visualizar:")
                        print(f"1. Copie o código acima")
                        print(f"2. Cole em: https://www.base64-image.de/")
                        print(f"3. Ou acesse: http://195.35.19.73:30800/manager/")

                    return data
                elif 'count' in data:
                    count = data.get('count', 0)
                    print(f"⏳ Aguardando QR Code... (tentativa {i+1}/{tentativas}, count: {count})")
                    time.sleep(3)
                else:
                    print(f"📊 Response: {data}")
                    time.sleep(3)
            else:
                print(f"❌ Status {response.status_code}: {response.text}")
                time.sleep(3)

        except Exception as e:
            print(f"❌ Erro: {e}")
            time.sleep(3)

    print("\n⚠️ Não foi possível obter o QR Code automaticamente.")
    print(f"👉 Acesse manualmente: http://195.35.19.73:30800/manager/")
    return None

def listar_instancias():
    """Lista todas as instâncias"""
    url = f"{API_URL}/instance/fetchInstances"

    response = requests.get(url, headers=headers)

    if response.status_code == 200:
        instancias = response.json()
        print(f"\n📋 Instâncias ativas:")
        for inst in instancias:
            print(f"  • {inst.get('instanceName')} - Status: {inst.get('status')}")
        return instancias
    else:
        print(f"❌ Erro ao listar: {response.text}")
        return []

if __name__ == "__main__":
    print("🚀 Evolution API - Gerador de QR Code Remoto")
    print(f"🌐 URL: {API_URL}")
    print(f"{'='*60}\n")

    # Nome da instância
    if len(sys.argv) > 1:
        nome_instancia = sys.argv[1]
    else:
        nome_instancia = input("Digite o nome da instância (ex: whatsapp-principal): ")

    # Criar instância
    resultado = criar_instancia(nome_instancia)

    if resultado:
        # Aguardar e obter QR Code
        time.sleep(5)
        qrcode = obter_qrcode(nome_instancia)

    # Listar instâncias
    print()
    listar_instancias()

    print(f"\n{'='*60}")
    print("✅ Pronto! Use o Manager para gerenciar:")
    print(f"   http://195.35.19.73:30800/manager/")
    print(f"{'='*60}")
