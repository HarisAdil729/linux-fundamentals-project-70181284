# Linux Fundamentals Semester Project

Portfolio website of **Muhammad Haris Adil** (BSRAI, The University of Lahore),
served by nginx inside a Docker container on an AWS EC2 Ubuntu server.

## Contents

- `site/` - static portfolio (4 HTML pages, `style.css`, `health.txt`, `images/`)
- `Dockerfile`, `.dockerignore`, `.gitignore`
- `scripts/` - `deploy.sh`, `healthcheck.sh`, `backup.sh`
- `evidence/` - screenshots and command outputs (no secrets)

## Build and run the container

```bash
docker build -t mysite:1.0 .
docker run -d --name portfolio --restart unless-stopped -p 80:80 mysite:1.0
curl -I http://localhost
```

## Deploy on EC2

1. Launch an Ubuntu LTS EC2 instance (free tier). Security group: SSH (22) from my IP only, HTTP (80).
2. Connect: `ssh -i key.pem ubuntu@PUBLIC_IP`
3. Install Docker:
   ```bash
   sudo apt update && sudo apt install -y docker.io
   sudo systemctl enable --now docker
   sudo usermod -aG docker ubuntu
   ```
4. Clone the repository and deploy:
   ```bash
   git clone https://github.com/YOUR-GITHUB-USERNAME/linux-fundamentals-project-70181284.git
   cd linux-fundamentals-project-70181284
   ./scripts/deploy.sh
   ```
5. Open `http://PUBLIC_IP` in a browser.

## Scripts

| Script | What it does | Exit codes |
|--------|--------------|-----------|
| `deploy.sh [version]` | builds image, replaces container, runs health check | 0 ok, 1 input, 2 build, 3 remove, 4 run, 5 health |
| `healthcheck.sh [url]` | reads HTTP status of `/health.txt`, logs the result | 0 = 200, 1 = failed, 2 = bad input |
| `backup.sh` | tar.gz of `site/` in `~/backups`, keeps last 3 | 0 ok, 1 no site, 2 folder, 3 tar |

cron jobs (`crontab -e`):

```
*/5 * * * * /home/ubuntu/linux-fundamentals-project-70181284/scripts/healthcheck.sh >> /home/ubuntu/cron-health.log 2>&1
0 2 * * * /home/ubuntu/linux-fundamentals-project-70181284/scripts/backup.sh >> /home/ubuntu/cron-backup.log 2>&1
```

## Hardening measures

1. System updated; automatic security updates (`unattended-upgrades`)
2. SSH: `PermitRootLogin no`, `PasswordAuthentication no`, key login only
3. UFW: default deny incoming, allow outgoing, allow only SSH and port 80
4. Only needed ports open; Docker publishes only port 80
5. Unneeded packages removed and services disabled (list in the report)
6. Login monitoring of failed SSH logins (`grep`, `awk`, `sort`, `uniq -c`)
7. Least privilege: key file 400, scripts 750, no secrets in repository or image
8. Security audit with Lynis and at least one suggestion applied
