#!/bin/bash

set -e

echo "================================================"
echo "  Jenkins Local Setup & Start Script"
echo "================================================"
echo ""

# Check Docker installation
echo "[*] Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    echo "✗ Docker is not installed. Please install Docker first."
    echo "  Download: https://www.docker.com/products/docker-desktop"
    exit 1
fi

echo "✓ Docker found: $(docker --version)"
echo ""

# Check Docker Compose
echo "[*] Checking Docker Compose..."
if ! command -v docker-compose &> /dev/null; then
    echo "✗ Docker Compose is not installed."
    exit 1
fi

echo "✓ Docker Compose found: $(docker-compose --version)"
echo ""

# Stop existing container if running
echo "[*] Checking for running Jenkins containers..."
if docker ps | grep -q jenkins-local; then
    echo "⚠ Stopping existing Jenkins container..."
    docker-compose down
    echo "✓ Existing Jenkins stopped"
fi
echo ""

# Start Jenkins
echo "[*] Starting Jenkins container..."
docker-compose up -d

echo "✓ Jenkins container started"
echo ""

# Wait for Jenkins to be ready
echo "[*] Waiting for Jenkins to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:8080/login > /dev/null 2>&1; then
        echo "✓ Jenkins is ready!"
        break
    fi
    echo "  Attempt $i/30 - Jenkins is starting..."
    sleep 2
done
echo ""

# Get initial admin password
echo "================================================"
echo "  Jenkins Access Information"
echo "================================================"
echo ""
echo "Web UI URL: http://localhost:8080"
echo ""
echo "Getting initial admin password..."
echo ""

JENKINS_HOME=$(docker inspect -f '{{ .Mounts | json }}' jenkins-local | grep -o '"/var/jenkins_home"' | head -1)

# Try to get password from container
if docker exec jenkins-local test -f /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null; then
    ADMIN_PASSWORD=$(docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword)
    echo "Initial Admin Password:"
    echo "  Username: admin"
    echo "  Password: $ADMIN_PASSWORD"
else
    echo "⚠ Initial admin password not found yet."
    echo "  Check Jenkins logs: docker logs jenkins-local"
fi

echo ""
echo "================================================"
echo ""
echo "📌 Next Steps:"
echo "  1. Open browser: http://localhost:8080"
echo "  2. Login with admin credentials above"
echo "  3. Complete Jenkins setup wizard"
echo "  4. Configure plugins as needed"
echo "  5. Create new pipeline job"
echo ""
echo "📚 Useful Commands:"
echo "  - View logs:      docker logs -f jenkins-local"
echo "  - Stop Jenkins:   docker-compose down"
echo "  - Restart:        docker-compose restart"
echo "  - Remove data:    docker-compose down -v"
echo ""
echo "================================================"
