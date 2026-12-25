# End-to-End CI/CD Pipeline with Jenkins, Docker & Nginx on AWS

GitHub push -> webhook -> Jenkins (build, test, deploy) -> Docker on EC2 -> Nginx (HTTPS)

## Setup (Ubuntu EC2)
1. Open ports 80 and 443; allow 22 and 8080 only from your IP. GitHub webhooks also need to reach 8080: add GitHub's hook IP ranges (https://api.github.com/meta).
2. Install Docker, Jenkins, Nginx, curl, certbot and python3-certbot-nginx.
3. `sudo usermod -aG docker jenkins && sudo systemctl restart jenkins`
4. `sudo cp nginx.conf /etc/nginx/conf.d/app.conf`, set your domain.
5. `echo "proxy_pass http://127.0.0.1:8001;" | sudo tee /etc/nginx/upstream-app.inc`
6. Allow Jenkins to reload Nginx (`sudo visudo -f /etc/sudoers.d/jenkins`):
   `jenkins ALL=(root) NOPASSWD: /usr/sbin/nginx, /usr/bin/tee /etc/nginx/upstream-app.inc`
7. `sudo certbot --nginx -d your-domain.example`
8. Jenkins: new Pipeline job from SCM. GitHub: webhook to `http://<EC2-IP>:8080/github-webhook/`

## Blue-green deploy
`deploy.sh` starts the new version on the free port, health-checks it, then switches Nginx. If the check fails, the old version stays live.

## Note
Lab project. Membership of the docker group and sudo on nginx are powerful rights; restrict them in production.
