# votingAPP

A containerized 3-tier distributed microservices voting application (`vote`, `worker`, `result`, `redis`, and `postgres`), built and automated following industry DevOps best practices.

![Architecture Diagram](architecture.png)

---

## Repository Initialization & Git Setup

Initialized the local workspace and linked it to the remote GitHub repository:

```bash
git init -b main                                         # Initialize Git and create the main branch
git add .                                                # Stage all project files
git commit -m "sharing all my code and worked files"     # Commit files to local repository
git remote add origin https://github.com
git push -u origin main                                  # Push local commits to GitHub
```

> **Note on Syncing & Cross-Platform Line Endings:**
> - When pushing to a GitHub repository initialized with a `README.md`, pull and merge unrelated histories first using `git pull origin main --allow-unrelated-histories`.
> - Added a `.gitattributes` file (`*.sh text eol=lf`) and set `git config --global core.autocrlf input` to prevent Windows (`CRLF`) line endings from breaking shell scripts inside Linux/Docker environments.

---

## Repository Strategy (3-Repo Policy)

Defined a clean separation of concerns across three repositories for production deployment:

1. **Application Repository (`votingAPP`):** Application source code, Dockerfiles, automation scripts, and CI pipelines (`.github/workflows/ci.yaml`).
2. **Infrastructure Repository:** Terraform configurations for provisioning cloud resources.
3. **GitOps Manifest Repository:** Kubernetes manifests and ArgoCD configuration (`argocd.yaml`) for continuous delivery.

---

## Day 01: Project Setup, Containerization & Architecture Analysis

### Work Completed
- **Repository Setup:** Cloned the distributed voting application from the Docker Samples Example Voting App repository and organized the core microservices (`vote`, `worker`, `result`, and `healthchecks`) into the local workspace.
- **Initial Deployment & Architecture Review:** Deployed the multi-container stack locally using Docker Compose (`docker compose up -d`) to analyze service communication (Python frontend, Redis queue, .NET worker, PostgreSQL database, and Node.js results app) and identify configuration gaps.

### Challenges & Solutions
1. **Missing Healthcheck Script:** The initial container startup failed because the standalone `healthchecks` directory was omitted from the workspace. Identified the root cause via container logs, copied the missing healthcheck script into the workspace, and mounted it properly.

   ![Missing Healthcheck Fix](image.png)

2. **Securing Hardcoded Database Credentials:** Replaced plain-text PostgreSQL credentials in `docker-compose.yml` with Docker Secrets. After switching to secrets, the database healthcheck failed due to an empty `POSTGRES_PASSWORD` variable. Updated the healthcheck script to read credentials dynamically from `POSTGRES_PASSWORD_FILE` (`/run/secrets/postgres_password`), restoring full stack health.

   ![Docker Secrets Configuration](image-1.png)

   ![Restored Stack Health](image-2.png)

---

## Day 02: Dockerfile & Compose Optimization

### Work Completed
Optimized the Dockerfiles by implementing industry best practices:
1. Used lightweight official base images (**Alpine**) to minimize image size.
2. Enhanced container security by configuring a **non-root user**.
3. Implemented **multi-stage builds** to separate build dependencies from the final runtime environment.
4. Added metadata `LABEL`s and documented network ports using `EXPOSE`.
5. Replaced hardcoded credentials with **Docker Secrets**.
6. Structured Dockerfile layers strategically to leverage build caching and reduce build times.

![Dockerfile Optimization](image-3.png)

### Challenges & Solutions
1. **Port Permissions with Non-Root User:** Running as a non-root user restricts access to privileged ports below `1024`. Resolved this by reconfiguring the application to listen on unprivileged ports above `1024` (e.g., `8080`).
2. **Layer Caching Order:** Reordered instructions so that frequently modified application code sits at the bottom of the Dockerfile, preserving cached dependency layers during rebuilds.
3. **Stale Cache During Updates:** Certain image updates were not reflecting due to cached layers. Resolved this by forcing clean rebuilds using:
   ```bash
   docker compose build --no-cache
   ```
4. **Build Failure from Target Mismatch:** The `vote` service in `docker-compose.yaml` specified `target: dev`, which caused the build to fail after removing the development stage. Removed the unnecessary `target` directive to streamline the configuration for production reuse.

![Compose Build Verification](image-4.png)

---

## Day 03: Lifecycle Automation with Bash Scripting & Logging

### Work Completed
Built three end-to-end Bash automation scripts inside `scripts/` using strict error handling (`set -euo pipefail` and `trap ... ERR`), arrays, loops, and structured timestamped logging:

1. **Build, Deploy & Test (`scripts/buildandtest.sh`):**
   - Iterates through all microservices (`vote`, `result`, `worker`) to build tagged Docker images (`myapp-<service>:v1`).
   - Starts the stack with `docker compose up -d` and triggers automated health checks.
   - Displays clean status milestones on the console while writing full Docker build/runtime output to `logs/buildandtest.log`.
2. **Service Health Verification (`scripts/healthcheck.sh`):**
   - Validates container health and endpoint availability after startup.
3. **Environment Teardown (`scripts/decommissionscript.sh`):**
   - Stops the Docker Compose stack (`docker compose down`) and safely cleans up leftover containers and Docker images.

### Useful Commands & Monitoring Notes
```bash
# Run lifecycle automation scripts
./scripts/buildandtest.sh
./scripts/decommissionscript.sh

# Monitor live container CPU, memory, and network usage
docker compose stats

# View or export service logs
docker compose logs -f
docker compose logs --timestamps > logs/votingapp_logs.txt
```

### Challenges & Solutions
1. **Console vs. Log File Separation:** Piping `docker build` directly into `tee` flooded the terminal. Kept `| tee -a "$logfile"` inside the `log()` helper function for clean milestone output while redirecting verbose Docker output with `>> "$logfile" 2>&1`.
2. **Safe Teardown Logic:** Prevented premature script exits (`exit 1`) in `decommissionscript.sh` when `docker compose down` had already removed all containers, ensuring image cleanup (`docker rmi`) still executes cleanly.
3. **Enforcing Linux Line Endings (`LF`):** Configured `.gitattributes` (`*.sh text eol=lf`) to prevent Windows `CRLF` characters from breaking script execution in Linux containers.


