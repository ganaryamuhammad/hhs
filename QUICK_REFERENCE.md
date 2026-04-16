# Jenkins Local - Quick Reference Guide

## 🚀 Quick Start

```powershell
# Windows - Run in PowerShell
.\start-jenkins.ps1
```

```bash
# Linux/Mac - Run in Terminal
chmod +x start-jenkins.sh
./start-jenkins.sh
```

## 📍 Access

- **Web UI**: http://localhost:8080
- **Username**: admin
- **Password**: Check output dari startup script

## ⚙️ Essential Commands

### Start/Stop

| Command | Purpose |
|---------|---------|
| `docker-compose up -d` | Start Jenkins background |
| `docker-compose down` | Stop Jenkins |
| `docker-compose restart` | Restart Jenkins |
| `docker-compose logs -f` | View live logs |

### Check Status

| Command | Purpose |
|---------|---------|
| `docker-compose ps` | List containers |
| `docker exec jenkins-local curl http://localhost:8080` | Health check |
| `docker inspect jenkins-local` | Detailed info |

### Get Admin Password

| Command | Purpose |
|---------|---------|
| `docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword` | Show password |

### Backup & Recovery

| Command | Purpose |
|---------|---------|
| `docker cp jenkins-local:/var/jenkins_home ./backup` | Backup jenkins_home |
| `docker cp ./backup/. jenkins-local:/var/jenkins_home` | Restore backup |

### Cleanup

| Command | Purpose |
|---------|---------|
| `docker-compose down -v` | Remove container + volume (⚠️ Data deleted) |
| `docker volume prune` | Remove unused volumes |
| `docker system prune` | Clean up Docker objects |

### Shell Access

| Command | Purpose |
|---------|---------|
| `docker exec -it jenkins-local bash` | Enter Jenkins container shell |
| `docker exec -it jenkins-local cat /var/jenkins_home/config.xml` | View Jenkins config |

## 🔧 Common Configuration Changes

### Change Port

**File**: `docker-compose.yml`

```yaml
ports:
  - "9090:8080"    # Change 8080 to 9090
  - "50000:50000"
```

```bash
docker-compose restart
```

**Access**: http://localhost:9090

### Increase Memory

**File**: `docker-compose.yml`

```yaml
environment:
  - JAVA_OPTS=-Xmx2g -Xms2g  # Changed from 512m to 2g
```

```bash
docker-compose restart
```

### Add Docker Socket Mount

**File**: `docker-compose.yml`

```yaml
volumes:
  - jenkins_home:/var/jenkins_home
  - /var/run/docker.sock:/var/run/docker.sock  # Add this
```

## 📝 Create Pipeline Job

**Step 1: Create Job**
- Click "New Item" → Name → Select "Pipeline" → OK

**Step 2: Configure**
- Scroll to "Pipeline" section
- Choose "Pipeline script" (inline) or "Pipeline script from SCM" (Git)

**Step 3: Simple Pipeline Script**

```groovy
pipeline {
    agent any
    
    stages {
        stage('Hello') {
            steps {
                echo 'Hello World!'
            }
        }
    }
}
```

**Step 4: Save & Build**
- Click "Save" → "Build Now"
- View output in "Console Output"

## 🔑 Security Tips

### Change Admin Password

1. Login sebagai admin
2. Click admin name (top right)
3. Click "Configure"
4. Change password
5. Click "Save"

### Create New User

1. "Manage Jenkins" → "Manage Users"
2. Click "Create User"
3. Fill form → Create

### Set Security Realm

1. "Manage Jenkins" → "Configure Global Security"
2. "Security Realm" → Choose method (Matrix-based, etc)
3. Apply permissions
4. "Save"

## 📊 Monitor Jenkins

### View System Info

```bash
docker exec jenkins-local curl http://localhost:8080/api/json | grep -i version
```

### Check Build History

- Dashboard → Click job name → Build history on left

### View Job Logs

- Job page → Click build number → "Console Output"

### Monitor Resource Usage

```bash
docker stats jenkins-local
```

## 🐛 Troubleshooting

### Jenkins Won't Start

```bash
# 1. Check logs
docker logs jenkins-local

# 2. Check if port is available
netstat -an | findstr 8080    # Windows
lsof -i :8080                 # Linux/Mac

# 3. Try restart
docker-compose restart
```

### Cannot Access Web UI

```bash
# 1. Verify container is running
docker-compose ps

# 2. Check IP address (not 127.0.0.1 for network access)
docker inspect jenkins-local | grep IPAddress

# 3. Try health check
docker exec jenkins-local curl http://localhost:8080/login
```

### Jenkins is Slow

```bash
# 1. Check available memory
docker stats jenkins-local

# 2. Increase memory in docker-compose.yml
# 3. Restart Jenkins
docker-compose restart
```

### Lost Initial Password

```bash
# 1. Reset admin password via Jenkins CLI
docker exec jenkins-local bash -c 'java -jar /usr/share/jenkins/jenkins.war --reset-admin-password'

# 2. Or regenerate
docker-compose down && docker-compose up -d
docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword
```

## 📚 Useful Links

- **Jenkins Official**: https://www.jenkins.io/
- **Pipeline Docs**: https://www.jenkins.io/doc/book/pipeline/
- **Blue Ocean**: https://www.jenkins.io/doc/book/blueocean/
- **Docker Docs**: https://docs.docker.com/

## 📞 Getting Help

1. Check logs: `docker logs jenkins-local`
2. Visit Jenkins UI: http://localhost:8080/manage
3. Check system logs: "Manage Jenkins" → "System Log"
4. Community forum: https://github.com/jenkinsci/jenkins/discussions

---

**Created**: 2024
**Last Updated**: 2024
**Version**: Jenkins LTS
