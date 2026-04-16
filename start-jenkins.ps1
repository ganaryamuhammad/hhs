# Jenkins Local Setup & Start Script for Windows

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  Jenkins Local Setup & Start Script" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Check Docker installation
Write-Host "[*] Checking Docker installation..." -ForegroundColor Yellow

try {
    $dockerVersion = docker --version
    Write-Host "✓ Docker found: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not installed. Please install Docker Desktop first." -ForegroundColor Red
    Write-Host "  Download: https://www.docker.com/products/docker-desktop" -ForegroundColor Gray
    exit 1
}

Write-Host ""

# Check Docker Compose
Write-Host "[*] Checking Docker Compose..." -ForegroundColor Yellow

try {
    $composeVersion = docker-compose --version
    Write-Host "✓ Docker Compose found: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker Compose is not installed." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Stop existing container if running
Write-Host "[*] Checking for running Jenkins containers..." -ForegroundColor Yellow

$running = docker ps --format "{{.Names}}" | Select-String "jenkins-local"
if ($running) {
    Write-Host "⚠ Stopping existing Jenkins container..." -ForegroundColor Yellow
    docker-compose down
    Write-Host "✓ Existing Jenkins stopped" -ForegroundColor Green
}

Write-Host ""

# Start Jenkins
Write-Host "[*] Starting Jenkins container..." -ForegroundColor Yellow
docker-compose up -d

Write-Host "✓ Jenkins container started" -ForegroundColor Green
Write-Host ""

# Wait for Jenkins to be ready
Write-Host "[*] Waiting for Jenkins to be ready..." -ForegroundColor Yellow

$maxAttempts = 30
$attempt = 0

while ($attempt -lt $maxAttempts) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/login" -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "✓ Jenkins is ready!" -ForegroundColor Green
            break
        }
    } catch {
        # Jenkins not ready yet
    }
    
    $attempt++
    Write-Host "  Attempt $attempt/$maxAttempts - Jenkins is starting..." -ForegroundColor Gray
    Start-Sleep -Seconds 2
}

Write-Host ""

# Display access information
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  Jenkins Access Information" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Web UI URL: http://localhost:8080" -ForegroundColor Cyan
Write-Host ""

Write-Host "Getting initial admin password..." -ForegroundColor Yellow
Write-Host ""

try {
    $adminPassword = docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword -ErrorAction SilentlyContinue
    
    if ($adminPassword) {
        Write-Host "Initial Admin Password:" -ForegroundColor Green
        Write-Host "  Username: admin" -ForegroundColor White
        Write-Host "  Password: $adminPassword" -ForegroundColor White
    } else {
        Write-Host "⚠ Initial admin password not found yet." -ForegroundColor Yellow
        Write-Host "  Check Jenkins logs: docker logs jenkins-local" -ForegroundColor Gray
    }
} catch {
    Write-Host "⚠ Could not retrieve password. Check logs:" -ForegroundColor Yellow
    Write-Host "  docker logs jenkins-local" -ForegroundColor Gray
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📌 Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Open browser: http://localhost:8080" -ForegroundColor White
Write-Host "  2. Login with admin credentials above" -ForegroundColor White
Write-Host "  3. Complete Jenkins setup wizard" -ForegroundColor White
Write-Host "  4. Configure plugins as needed" -ForegroundColor White
Write-Host "  5. Create new pipeline job" -ForegroundColor White
Write-Host ""
Write-Host "📚 Useful Commands:" -ForegroundColor Cyan
Write-Host "  - View logs:      docker logs -f jenkins-local" -ForegroundColor Gray
Write-Host "  - Stop Jenkins:   docker-compose down" -ForegroundColor Gray
Write-Host "  - Restart:        docker-compose restart" -ForegroundColor Gray
Write-Host "  - Remove data:    docker-compose down -v" -ForegroundColor Gray
Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
