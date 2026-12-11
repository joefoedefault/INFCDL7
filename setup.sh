#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if ! command -v docker &>/dev/null; then
    echo "❌ Docker est requis mais introuvable."
    exit 1
fi


IMAGE="${IMAGE_OWNER:-joefoe/infcdl7:latest}"
echo "Récupération de l'image : ${IMAGE}"
docker pull "${IMAGE}"


if [[ ! -f .env ]]; then
    echo "X Aucun fichier .env trouvé."
    if [[ -f .env.example ]]; then
        cp .env.example .env
        echo "Copie de .env.example → .env (à personnaliser)"
        echo "Veuillez modifier le fichier .env"
        exit 1
    else
        echo "Créez un fichier .env manuellement."
        exit 1
    fi
fi


echo ""
echo "Montage de la stack Docker…"
docker compose up -d

echo ""
echo "Stack montée avec succès !"
echo "WordPress  → http://localhost:8000"
echo "phpMyAdmin → http://localhost:8080"
