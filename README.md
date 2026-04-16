# Jenkins Local Setup Guide

Panduan lengkap untuk setup dan menjalankan Jenkins secara lokal yang dapat diakses via web browser.

## 📋 Prasyarat

- **Docker Desktop** (Windows/Mac) atau Docker Engine (Linux)
- **Docker Compose** (biasanya sudah termasuk dengan Docker Desktop)
- **RAM minimal**: 2GB (recommended 4GB)
- **Disk space**: 2GB untuk Jenkins home

## 🚀 Quick Start

### Windows (PowerShell)

```powershell
# Jalankan script setup
.\start-jenkins.ps1
```

### Linux/Mac (Bash)

```bash
# Buat file executable
chmod +x start-jenkins.sh

# Jalankan script setup
./start-jenkins.sh
```

### Manual Start

```bash
# Navigate ke direktori ini
cd jenkins-local-setup

# Start Jenkins
docker-compose up -d

# Check status
docker-compose ps
```

## 🌐 Akses Jenkins

**URL**: `http://localhost:8080`

### Login Awal

1. Buka browser ke `http://localhost:8080`
2. Username: `admin`
3. Password: Lihat di output script atau jalankan:
   ```bash
   docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword
   ```

## 📦 File Structure

```
jenkins-local-setup/
├── Jenkinsfile              # Pipeline sederhana untuk contoh
├── docker-compose.yml       # Docker Compose configuration
├── start-jenkins.sh        # Script setup untuk Linux/Mac
├── start-jenkins.ps1       # Script setup untuk Windows
├── Dockerfile              # (Optional) Custom Jenkins image
└── README.md              # Dokumentasi ini
```

## 🔧 Konfigurasi

### Docker Compose Environment

File `docker-compose.yml` mengkonfigurasi:

- **Port 8080**: Web UI Jenkins
- **Port 50000**: Jenkins agent communication
- **Java Memory**: `-Xmx512m -Xms512m` (bisa disesuaikan di docker-compose.yml)
- **Volume**: `jenkins_home` untuk persistent data

### Customize Memory

Edit `docker-compose.yml`:

```yaml
environment:
  - JAVA_OPTS=-Xmx2g -Xms1g  # Ubah sesuai kebutuhan
```

Kemudian restart:
```bash
docker-compose restart
```

### Customize Port

Edit `docker-compose.yml`:

```yaml
ports:
  - "9090:8080"    # Akses di http://localhost:9090
  - "50000:50000"
```

## 📝 Create Your First Pipeline

### 1. Login ke Jenkins

Buka `http://localhost:8080` dan login

### 2. Create New Item

- Klik "New Item"
- Masukkan nama job (misal: "My First Pipeline")
- Pilih "Pipeline"
- Klik "OK"

### 3. Configure Pipeline

**Option A: Pipeline script directly**

```groovy
pipeline {
    agent any
    
    stages {
        stage('Hello') {
            steps {
                echo 'Hello from Jenkins Pipeline!'
                sh 'echo Current date: $(date)'
            }
        }
        
        stage('Build') {
            steps {
                echo 'Building application...'
                // Tambahkan build command
            }
        }
    }
}
```

**Option B: Pipeline from SCM**

- Pilih "Pipeline script from SCM"
- Masukkan repository URL
- Branch: `main` atau `master`
- Script path: `Jenkinsfile`

### 4. Build Job

- Klik "Build Now"
- View build progress di "Console Output"

## 🛠️ Common Commands

### View Logs

```bash
# Real-time logs
docker logs -f jenkins-local

# Last 100 lines
docker logs --tail 100 jenkins-local
```

### Stop Jenkins

```bash
docker-compose down
```

### Restart Jenkins

```bash
docker-compose restart
```

### Remove All Data

```bash
# Hapus container dan volume
docker-compose down -v

# Atau hanya volume
docker volume rm jenkins-local-setup_jenkins_home
```

### Shell Access

```bash
docker exec -it jenkins-local bash
```

### Check Container Status

```bash
docker-compose ps
```

## 🔗 Network Access

### Local Access

- **Direct**: `http://localhost:8080`
- **From Docker**: `http://jenkins-local:8080`

### Network Access (dari machine lain)

```
http://<YOUR_MACHINE_IP>:8080
```

Cari IP machine:

**Windows**:
```powershell
ipconfig
```

**Linux/Mac**:
```bash
hostname -I
# atau
ifconfig
```

## 📚 Plugin Management

### Install Plugin

1. Login ke Jenkins
2. Go to "Manage Jenkins" → "Manage Plugins"
3. Tab "Available"
4. Search plugin (misal: "Git")
5. Check checkbox
6. Klik "Install without restart"

### Recommended Plugins

- **Git**: Version control integration
- **Pipeline**: Build pipelines
- **Blue Ocean**: Jenkins UI
- **Email Extension**: Email notifications
- **Docker**: Docker integration
- **Kubernetes**: K8s deployment

## 🚨 Troubleshooting

### Jenkins Won't Start

```bash
# Check logs
docker logs jenkins-local

# Verify ports are available
netstat -an | findstr 8080  # Windows
lsof -i :8080               # Linux/Mac
```

### Cannot Access from Browser

1. Ensure Jenkins is running:
   ```bash
   docker-compose ps
   ```

2. Wait longer (first start bisa 1-2 menit)

3. Check firewall:
   - Windows: Allow port 8080 di Windows Firewall
   - Linux: `sudo ufw allow 8080`

### Jenkins is Slow

Increase memory in `docker-compose.yml`:
```yaml
environment:
  - JAVA_OPTS=-Xmx2g -Xms2g
```

### Port Already in Use

Either:
1. Change port di `docker-compose.yml`
2. Atau stop service lain yang pakai port 8080

### Can't Connect to Docker Socket

Pastikan Docker daemon running:
```bash
docker ps  # Should show running containers
```

## 📖 Additional Resources

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Jenkins Pipeline Documentation](https://www.jenkins.io/doc/book/pipeline/)
- [Docker Documentation](https://docs.docker.com/)
- [Groovy Documentation](https://groovy-lang.org/documentation.html)

## 💡 Best Practices

1. **Backup Data**
   ```bash
   docker cp jenkins-local:/var/jenkins_home ./jenkins_backup
   ```

2. **Regular Updates**
   ```bash
   docker-compose pull
   docker-compose up -d
   ```

3. **Security**
   - Change default admin password
   - Use SSH key untuk Jenkins user
   - Restrict network access

4. **Pipeline Best Practices**
   - Use stages untuk clarity
   - Add error handling
   - Log output untuk debugging
   - Use credentials untuk sensitive data

## 📝 Example Jenkinsfile

```groovy
pipeline {
    agent any
    
    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timestamps()
        timeout(time: 1, unit: 'HOURS')
    }
    
    environment {
        APP_NAME = 'my-app'
        BUILD_ENV = 'local'
    }
    
    stages {
        stage('Preparation') {
            steps {
                echo "========== Preparing =========="
                echo "Build: ${BUILD_NUMBER}"
                echo "App: ${APP_NAME}"
            }
        }
        
        stage('Build') {
            steps {
                echo "========== Building =========="
                // Add your build commands
                sh 'echo "Build completed"'
            }
        }
        
        stage('Test') {
            steps {
                echo "========== Testing =========="
                // Add your test commands
                sh 'echo "Tests completed"'
            }
        }
        
        stage('Deploy') {
            steps {
                echo "========== Deploying =========="
                // Add your deploy commands
                sh 'echo "Deployment completed"'
            }
        }
    }
    
    post {
        always {
            echo "========== Pipeline Finished =========="
        }
        success {
            echo "✓ Success"
        }
        failure {
            echo "✗ Failed"
        }
    }
}
```

## 🆘 Support

Jika mendapat error:
1. Check logs: `docker logs jenkins-local`
2. Verify requirements terpenuhi
3. Try clean restart: `docker-compose down && docker-compose up -d`
4. Consult Jenkins docs atau community forum

---

**Last Updated**: 2024
**Jenkins Version**: LTS (Latest)
**Docker**: Required
