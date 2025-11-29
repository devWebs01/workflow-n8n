# n8n Docker Setup with Cloudflare Tunnel Integration

## 📋 Overview

Konfigurasi Docker Compose untuk n8n yang terintegrasi dengan Cloudflare Tunnel, memungkinkan akses aman melalui domain `https://local.testingbae0000.my.id/`.

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Cloudflare    │    │   Docker Host   │    │   n8n Container │
│     Tunnel      │◄──►│  (Linux Mint)   │◄──►│     n8n App     │
│                 │    │                 │    │                 │
│ local.testing-  │    │ Port 5678:5678  │    │ Port 5678       │
│ bae0000.my.id   │    │                 │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🚀 Quick Start

### 1. Jalankan Setup Script

```bash
./setup.sh
```

### 2. Konfigurasi Cloudflare Tunnel

Pastikan Cloudflare Tunnel Anda mengarah ke:
- **Service:** HTTP
- **URL:** http://localhost:5678
- **Domain:** local.testingbae0000.my.id

## 📁 File Structure

```
N8N/
├── docker-compose.yml    # Konfigurasi Docker Compose utama
├── .env                 # Environment variables
├── setup.sh            # Setup automation script
├── data/               # Volume untuk n8n data (auto-created)
├── backups/            # Volume untuk backup (auto-created)
└── README.md           # Documentation ini
```

## ⚙️ Konfigurasi Penting

### Environment Variables

| Variable | Nilai | Deskripsi |
|----------|-------|-----------|
| `N8N_HOST` | `local.testingbae0000.my.id` | Domain untuk Cloudflare Tunnel |
| `N8N_PROTOCOL` | `https` | Protocol HTTPS untuk tunnel |
| `WEBHOOK_URL` | `https://local.testingbae0000.my.id/` | Base URL untuk webhooks |
| `N8N_ENCRYPTION_KEY` | Auto-generated | Key untuk enkripsi data sensitif |

### Network Configuration

- **Network Name:** `n8n_network`
- **Subnet:** `172.20.0.0/16`
- **Driver:** Bridge

### Resource Limits

- **Memory Limit:** 2GB
- **CPU Limit:** 1.0 cores
- **Memory Reserved:** 512MB

## 🔧 Management Commands

### Start Service
```bash
docker-compose up -d
```

### Stop Service
```bash
docker-compose down
```

### View Logs
```bash
docker-compose logs -f n8n
```

### View Status
```bash
docker-compose ps
```

### Update n8n
```bash
docker-compose pull
docker-compose up -d
```

### Backup Data
```bash
tar -czf backup-$(date +%Y%m%d-%H%M%S).tar.gz data/
```

## 🔒 Security Configuration

### Authentication
- Basic Auth aktif dengan email dan password
- Cookie suffix untuk session management
- Encryption key untuk data sensitif

### Network Security
- Custom network untuk isolasi
- Port binding hanya ke localhost
- Health checks untuk monitoring

## 🌐 Access Information

### Local Development
- **URL:** http://localhost:5678
- **Username:** testingbae66@gmail.com
- **Password:** Pa$$w0rd!

### Production (Cloudflare Tunnel)
- **URL:** https://local.testingbae0000.my.id/
- **Username:** testingbae66@gmail.com
- **Password:** Pa$$w0rd!

## 📊 Monitoring

### Health Check
Container dilengkapi dengan health check setiap 30 detik:
- **Endpoint:** http://localhost:5678/healthz
- **Timeout:** 10 detik
- **Retries:** 3 kali

### Logging
- **Level:** Info
- **Output:** Console
- **Retention:** Execution data selama 7 hari

## 🔧 Troubleshooting

### Container tidak mau start
```bash
# Check logs
docker-compose logs n8n

# Check container status
docker-compose ps

# Restart container
docker-compose restart n8n
```

### Cloudflare Tunnel tidak connect
1. Pastikan container n8n running
2. Check port: `netstat -tlnp | grep 5678`
3. Verify tunnel configuration di Cloudflare dashboard

### Performance issues
1. Check resource usage: `docker stats`
2. Review execution data size
3. Cleanup old executions di n8n UI

## 📝 Best Practices

1. **Security:** Ganti password dan encryption key untuk production
2. **Backup:** Schedule regular backup untuk data directory
3. **Monitoring:** Monitor health check dan resource usage
4. **Updates:** Keep n8n image updated
5. **Network:** Use custom network untuk komunikasi antar container

## 🤝 Integrasi dengan Container Lain

Untuk menghubungkan n8n dengan container Docker lainnya:

```yaml
# Contoh integrasi dengan database container
services:
  postgres:
    image: postgres:13
    networks:
      - n8n_network

  n8n:
    # ... konfigurasi n8n
    networks:
      - n8n_network
    environment:
      - DB_TYPE=postgresdb
      - DB_POSTGRESDB_HOST=postgres
      - DB_POSTGRESDB_PORT=5432
      - DB_POSTGRESDB_DATABASE=n8n
      - DB_POSTGRESDB_USER=n8n
      - DB_POSTGRESDB_PASSWORD=your_password
```

## 📞 Support

Jika mengalami masalah:
1. Check logs: `docker-compose logs n8n`
2. Verify network connectivity
3. Pastikan Cloudflare Tunnel configuration benar
4. Review resource usage

---

**🎉 Konfigurasi Anda siap digunakan! n8n sekarang terintegrasi dengan Cloudflare Tunnel dan dapat diakses dengan aman.**# workflow-n8n
# workflow-n8n
# workflow-n8n
# workflow-n8n
