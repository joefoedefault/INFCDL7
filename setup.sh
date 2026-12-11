#!/usr/bin/env bash

set -euo pipefail

GIT_REPO="${GIT_REPO:-}"

if [[ -z "$GIT_REPO" ]]; then
    echo "❌ Définissez GIT_REPO (ex: GIT_REPO=https://github.com/xxx/yyy.git bash setup.sh)"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"


echo "Récupération du code depuis : ${GIT_REPO}"
if [[ -d "${SCRIPT_DIR}/.git" ]]; then
    echo "Repo déjà cloné -> mise à jour avec git pull…"
    cd "$SCRIPT_DIR" && git pull --ff-only
else
    echo "Clonage du repo dans ${SCRIPT_DIR}…"
    git clone "$GIT_REPO" "$SCRIPT_DIR"
fi


if [[ ! -f .env ]]; then
    echo "Aucun fichier .env trouvé."
    if [[ -f .env.example ]]; then
        cp .env.example .env
        echo "Copie de .env.example -> .env (à personnaliser)"
    else
        echo "Créez un fichier .env manuellement."
        exit 1
    fi
fi

echo ""
echo "Montage de la stack Docker…"
docker compose up -d --build

echo ""
echo "Stack montée avec succès !"
echo "WordPress -> http://localhost:8000"
echo "phpMyAdmin -> http://localhost:8080"
