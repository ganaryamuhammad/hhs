# Jenkins Local Setup - File Summary

## 📁 Struktur Folder
```
jenkins-local-setup/
├── Jenkinsfile                      # Pipeline sederhana untuk contoh
├── Jenkinsfile-advanced.groovy      # Pipeline kompleks dengan multiple stages
├── docker-compose.yml               # Docker Compose configuration
├── Dockerfile                       # Custom Jenkins image (optional)
├── start-jenkins.sh                 # Script setup untuk Linux/Mac
├── start-jenkins.ps1                # Script setup untuk Windows PowerShell
├── health-check.sh                  # Health check monitoring script
├── plugins.txt                      # List plugin untuk auto-install
├── .env.example                     # Environment variables template
├── index.html                       # Dashboard HTML untuk akses cepat
├── README.md                        # Dokumentasi lengkap
├── QUICK_REFERENCE.md               # Quick reference commands
└── FILE_STRUCTURE.md                # File ini
```

## 📄 Deskripsi File

### Setup & Startup Files

**1. docker-compose.yml**
- Konfigurasi Docker Compose untuk Jenkins
- Expose port 8080 (web) dan 50000 (agent)
- Persistent storage via jenkins_home volume
- Health check configuration
- Memory limit 512MB (bisa diubah)

**2. start-jenkins.sh** (Linux/Mac)
- Automated setup script untuk Linux/Mac
- Cek Docker dan Docker Compose
- Auto-start Jenkins container
- Display initial admin password
- User-friendly output dengan color coding

**3. start-jenkins.ps1** (Windows)
- PowerShell version dari startup script
- Optimized untuk Windows 10/11
- Same functionality seperti Bash version
- Warna-coded output untuk clarity

### Pipeline Files

**4. Jenkinsfile** ✅ SIMPLE (Recommended untuk memulai)
- Basic pipeline dengan 4 stages: Checkout, Build, Test, Deploy
- Perfect untuk learning
- Mudah dipahami
- Pre-built dengan best practices

**5. Jenkinsfile-advanced.groovy**
- Advanced multi-stage pipeline dengan 13+ stages
- Parameter support (environment selection)
- Conditional stage execution
- Build triggers
- Comprehensive post-build actions
- Real-world example

### Configuration Files

**6. docker-compose.yml**
- Complete Docker setup
- Root access untuk Docker integration
- timezone setting (Asia/Jakarta)
- Logging configuration
- Health check setup

**7. Dockerfile**
- Optional custom Jenkins image
- Pre-install dependencies
- Docker CLI inside Jenkins
- Plugin auto-install capability

**8. plugins.txt**
- List popular plugins untuk auto-install
- Include Git, Docker, Kubernetes
- Email notifications
- UI improvements (Blue Ocean)

**9. .env.example**
- Environment variables template
- Copy to .env dan customize
- Memory, CPU, port settings
- Timezone dan logging options

### Documentation Files

**10. README.md** 📖 COMPREHENSIVE GUIDE
- Step-by-step setup
- Prerequisites checklist
- Quick start untuk Windows/Linux/Mac
- Konfigurasi detail
- Create first pipeline guide
- Troubleshooting section
- Best practices

**11. QUICK_REFERENCE.md** ⚡ CHEAT SHEET
- Essential commands table
- Configuration changes
- Security tips
- Monitoring commands
- Troubleshooting quick fixes
- Organized dalam table format

**12. index.html** 🌐 DASHBOARD
- Beautiful HTML dashboard
- Quick access links
- Documentation links
- Command reference
- Responsive design
- Status indicator

### Utility Scripts

**13. health-check.sh**
- Monitor Jenkins health
- Retry mechanism
- Display system info
- Resource usage monitoring
- Exit codes untuk automation

## 🚀 Cara Menggunakan

### Quick Start (Windows)

```powershell
# 1. Navigate ke folder
cd jenkins-local-setup

# 2. Run startup script
.\start-jenkins.ps1

# 3. Copy password dari output
# 4. Buka http://localhost:8080 di browser
# 5. Login dengan admin + password
```

### Quick Start (Linux/Mac)

```bash
# 1. Navigate ke folder
cd jenkins-local-setup

# 2. Make script executable
chmod +x start-jenkins.sh

# 3. Run startup script
./start-jenkins.sh

# 4. Copy password dari output
# 5. Buka http://localhost:8080 di browser
```

### Manual Start

```bash
# Navigate ke folder
cd jenkins-local-setup

# Start Jenkins
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker logs -f jenkins-local

# Get initial password
docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword
```

## 📍 Akses Jenkins

**URL**: `http://localhost:8080`

**Default Credentials**:
- Username: `admin`
- Password: (dari output startup script atau logs)

**Dashboard HTML**: Buka `index.html` di browser untuk quick access links

## ⚙️ Konfigurasi Umum

### Ubah Port (default 8080)

Edit `docker-compose.yml`:
```yaml
ports:
  - "9090:8080"    # Ubah port 8080 ke 9090
```

### Ubah Memory (default 512MB)

Edit `docker-compose.yml`:
```yaml
environment:
  - JAVA_OPTS=-Xmx2g -Xms2g    # Ubah ke 2GB
```

### Install Custom Plugins

Edit `plugins.txt` dan uncomment Dockerfile, lalu:
```bash
docker build -t jenkins-custom .
# Update docker-compose.yml untuk use jenkins-custom image
```

## 🔧 Useful Commands

| Command | Purpose |
|---------|---------|
| `docker-compose up -d` | Start Jenkins |
| `docker-compose down` | Stop Jenkins |
| `docker-compose restart` | Restart Jenkins |
| `docker-compose ps` | Check status |
| `docker logs -f jenkins-local` | View logs real-time |
| `docker-compose down -v` | Remove all (incl. data) |

## 📊 File Purpose Matrix

| File | Purpose | When to Use |
|------|---------|------------|
| **Jenkinsfile** | Simple pipeline example | Learning, basic CI/CD |
| **Jenkinsfile-advanced.groovy** | Complex pipeline | Production, advanced builds |
| **docker-compose.yml** | Container orchestration | Running Jenkins |
| **start-jenkins.sh** | Automated setup | Linux/Mac |
| **start-jenkins.ps1** | Automated setup | Windows |
| **README.md** | Full documentation | Reference, learning |
| **QUICK_REFERENCE.md** | Command cheatsheet | Daily operations |
| **index.html** | Quick dashboard | Web access, links |
| **health-check.sh** | Monitoring | Troubleshooting |

## ✅ Checklist untuk Setup

- [ ] Install Docker Desktop
- [ ] Download/Extract ke folder
- [ ] Run startup script (start-jenkins.ps1 atau start-jenkins.sh)
- [ ] Wait untuk Jenkins ready (~2 min)
- [ ] Open http://localhost:8080
- [ ] Login dengan admin + password
- [ ] Complete Jenkins setup wizard
- [ ] Install recommended plugins
- [ ] Create test job dengan Jenkinsfile
- [ ] Run first build

## 🎯 Next Steps

1. **Explore Jenkins Dashboard**
   - Familiarize dengan UI
   - Check system settings
   - Install additional plugins

2. **Create Your First Job**
   - Use simple Jenkinsfile sebagai starting point
   - Test dengan local commands
   - Monitor build logs

3. **Integrate dengan VCS**
   - Connect ke GitHub/GitLab
   - Setup webhooks
   - Automate builds on push

4. **Setup Notifications**
   - Email alerts
   - Slack integration
   - Custom webhooks

5. **Scale & Optimize**
   - Add Jenkins agents
   - Increase resources
   - Implement advanced pipeline

## 📞 Need Help?

1. Check **README.md** untuk detailed guide
2. Check **QUICK_REFERENCE.md** untuk commands
3. View logs: `docker logs jenkins-local`
4. Health check: `./health-check.sh`

## 🔒 Security Notes

- Change default admin password
- Generate API tokens untuk automation
- Use SSH keys untuk Git integration
- Create dedicated Jenkins user (bukan admin)
- Backup jenkins_home folder regularly

---

**Ready to use!** Start dengan running startup script sesuai OS Anda.
