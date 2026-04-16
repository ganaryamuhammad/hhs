#!/bin/bash
# Jenkins Health Check Script
# Monitors Jenkins health and connectivity

set -e

JENKINS_URL="${1:-http://localhost:8080}"
CHECK_INTERVAL="${2:-30}"  # seconds
MAX_RETRIES="${3:-5}"

echo "================================================"
echo "Jenkins Health Check Monitor"
echo "================================================"
echo "URL: $JENKINS_URL"
echo "Interval: ${CHECK_INTERVAL}s"
echo "Max Retries: $MAX_RETRIES"
echo ""

# Function to check health
check_health() {
    local attempt=$1
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Attempt $attempt..."
    
    # Check HTTP connectivity
    if curl -s -f -m 5 "$JENKINS_URL/login" > /dev/null 2>&1; then
        echo "✓ Jenkins is online and responding"
        return 0
    else
        echo "✗ Jenkins is not responding"
        return 1
    fi
}

# Function to get Jenkins info
get_jenkins_info() {
    echo ""
    echo "Jenkins System Information:"
    echo "============================"
    
    # Get version
    VERSION=$(curl -s -I "$JENKINS_URL" | grep -i "X-Jenkins:" | cut -d' ' -f2- || echo "Unknown")
    echo "Version: $VERSION"
    
    # Get Jenkins CLI version if available
    if [ -f "/var/jenkins_home/jenkins-cli.jar" ]; then
        echo "CLI: Available"
    fi
    
    # Get active executors
    ACTIVE_JOBS=$(curl -s "$JENKINS_URL/api/json" 2>/dev/null | grep -o '"active":true' | wc -l || echo "Unknown")
    echo "Active Jobs: $ACTIVE_JOBS"
}

# Function to check resources
check_resources() {
    echo ""
    echo "Container Resources:"
    echo "===================="
    
    if command -v docker &> /dev/null; then
        if docker ps | grep -q jenkins-local; then
            echo "Container Status: Running"
            
            # Get memory usage
            docker stats jenkins-local --no-stream --format "Memory: {{.MemUsage}}"
            docker stats jenkins-local --no-stream --format "CPU: {{.CPUPerc}}"
        else
            echo "Container Status: Not running"
        fi
    fi
}

# Main loop
attempt=1
while [ $attempt -le $MAX_RETRIES ]; do
    if check_health $attempt; then
        get_jenkins_info
        check_resources
        
        echo ""
        echo "✓ Health check passed!"
        exit 0
    fi
    
    if [ $attempt -lt $MAX_RETRIES ]; then
        echo "Retrying in ${CHECK_INTERVAL}s..."
        sleep $CHECK_INTERVAL
    fi
    
    attempt=$((attempt + 1))
done

echo ""
echo "✗ Health check failed after $MAX_RETRIES attempts"
exit 1
