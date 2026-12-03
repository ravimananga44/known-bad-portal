# Known-bad student portal (test case)

A deliberately insecure Docker Compose app used as the **baseline test case** for the secrets management project.
Every secret here is **FAKE**. Do not reuse this pattern for anything real.

## What is deliberately wrong
| # | Problem | Where | Should be caught by |
|---|---|---|---|
| 1 | Database password in plain text | `docker-compose.yml` | gitleaks, Trivy, check.sh |
| 2 | Same password repeated as an env var | `docker-compose.yml` | check.sh (docker inspect, env) |
| 3 | `.env` file with a token committed to Git | `.env` | gitleaks, Trivy |
| 4 | API key hardcoded in source code | `app/config.py` | gitleaks, Trivy |
| 5 | API key baked into the image | `app/Dockerfile` | gitleaks, Trivy image scan |
| 6 | TLS private key stored in the repo | `certs/server.key` | gitleaks, Trivy |
| 7 | Outdated base image, runs as root | `app/Dockerfile` | Trivy (vulnerabilities, misconfig) |

## How to run it
1. Create a **new private** GitHub repo called `known-bad-portal`. Keep it separate from your main project repo, because your main repo's `.gitignore` blocks `.env` and `*.key` files.
2. Unzip this folder, then in Git Bash or the terminal:
   ```bash
   cd known-bad-portal
   git init
   git add .
   git commit -m "Known-bad baseline"
   git branch -M main
   git remote add origin https://github.com/YOUR-USERNAME/known-bad-portal.git
   git push -u origin main
   ```
3. On GitHub, open the **Actions** tab. The `security-scan` pipeline runs automatically.
4. When it finishes, download **scan-reports** at the bottom of the run page. It contains:
   - `gitleaks.json` / `gitleaks.txt`: secrets found in code and Git history
   - `trivy-files.txt`: secrets and misconfigurations in the repo files
   - `trivy-image.txt`: vulnerabilities and secrets in the built image
   - `exposure.txt`: where the database password ends up once deployed

## Git history test (optional)
Delete a secret and push again. gitleaks should still find it, because Git keeps the old commit:
```bash
git rm app/config.py
git commit -m "Remove hardcoded key"
git push
```

## Next step
Make a fixed version (SOPS, pipeline secrets, or OpenBao), push it, and compare the new reports with these.
