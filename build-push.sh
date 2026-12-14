#!/usr/bin/env bash
set -euo pipefail

DOCKERHUB_USER="${DOCKERHUB_USER:-joefoe}"
IMAGE_NAME="${IMAGE_NAME:-infcdl7}"
TAG="${TAG:-latest}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if ! command -v docker &>/dev/null; then
    echo "❌ Docker est requis mais introuvable."
    exit 1
fi

cat > "$SCRIPT_DIR/Dockerfile" << 'DOCKERFILE'
FROM wordpress:php8.3-apache

LABEL maintainer="owner <email@example.com>" \
      description="Image WordPress propriétaire avec wp-content embarqué"

# Copie du contenu personnalisé dans l'image
COPY wp-content/ /var/www/html/wp-content/

# Permissions propres à WordPress
RUN chown -R www-data:www-data /var/www/html \
 && find /var/www/html -type d -exec chmod 755 {} + \
 && find /var/www/html -type f     -exec chmod 644 {} +

EXPOSE 80

CMD ["apache2-foreground"]
DOCKERFILE

echo "Dockerfile généré dans : $SCRIPT_DIR/Dockerfile"

IMAGE_TAG="${DOCKERHUB_USER}/${IMAGE_NAME}:${TAG}"
echo ""
echo "Construction de l'image -> ${IMAGE_TAG}"
docker build -t "$IMAGE_TAG" "$SCRIPT_DIR"

echo ""
echo "Push vers Docker Hub…"

if [[ -z "$DOCKERHUB_USER" ]]; then
    echo "❌ Définissez DOCKERHUB_USER (ex: DOCKERHUB_USER=nom_utilisateur bash build-push.sh)"
    exit 1
fi

docker push "$IMAGE_TAG"

echo ""
echo "Image pushée avec succès :"
echo "docker run -d -p 80:80 --name monsite ${IMAGE_TAG}"
