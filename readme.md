# VotingAPP
it consists of the code. all the three microserives files. 


I created the empty repo "votingAPP" in git and linked it to my workspace. using commands

git init -b main    # to initiate and create main branch
git add .           # adding all the files to stagging area
git commit -m "sharing all my code and worked files"    #commiting all the code to local repo
git remote add origin <repo link>       #adding remote repo link to this local repo
git push -u origin main         # to push code to the remote repo. 




Day 01: Project Setup, Containerization & Architecture Analysis
• Repository Setup: Cloned the distributed voting application from the Docker Samples Example Voting App repository and organized the core microservices (vote, worker, result, and healthchecks) into the local workspace.
• Initial Deployment & Architecture Review: Deployed the multi-container stack locally using Docker Compose to analyze service communication (Python frontend, Redis queue, .NET worker, PostgreSQL database, and Node.js results app) and identify configuration gaps.
Challenges & Solutions:
1. Missing Healthcheck Script: The initial container startup failed because the standalone healthchecks directory was omitted from the workspace. Identified the root cause via container logs, copied the missing healthcheck script into the workspace, and mounted it properly.

![alt text](image.png)

2. Securing Hardcoded Database Credentials: Replaced plain-text PostgreSQL credentials in docker-compose.yml with Docker Secrets. After switching to secrets, the database healthcheck failed due to an empty POSTGRES_PASSWORD variable. Updated the healthcheck script to read credentials dynamically from POSTGRES_PASSWORD_FILE (/run/secrets/postgres_password), restoring full stack health.

![alt text](image-1.png)


![alt text](image-2.png)

Repository Strategy (3-Repo Policy):
Defined a clean separation of concerns across three repositories for production deployment:
1. Application Repository: Application source code, Dockerfiles, and CI pipelines (.github/workflows/ci.yaml).
2. Infrastructure Repository: Terraform configurations for provisioning cloud resources.
3. GitOps Manifest Repository: Kubernetes manifests and ArgoCD configuration (argocd.yaml) for continuous delivery.


Day 2: Dockerfile & Compose Optimization

Optimized the Dockerfiles by implementing industry best practices:
1. Used lightweight official base images (Alpine) to minimize image size.
2. Enhanced container security by configuring a non-root user.
3. Implemented multi-stage builds to separate build dependencies from the final runtime environment.
4. Added metadata LABELs and documented network ports using EXPOSE.
5. Replaced hardcoded credentials with Docker Secrets.
6. Structured Dockerfile layers strategically to leverage build caching and reduce build times.

![alt text](image-3.png)

Challenges & Solutions:
1. Port Permissions with Non-Root User: Running as a non-root user restricts access to privileged ports below 1024. Resolved this by reconfiguring the application to listen on unprivileged ports above 1024 (e.g., 8080).
2. Layer Caching Order: Reordered instructions so that frequently modified application code sits at the bottom of the Dockerfile, preserving cached dependency layers during rebuilds.
3. Stale Cache During Updates: Certain image updates were not reflecting due to cached layers. Resolved this by forcing clean rebuilds using docker compose build --no-cache.
4. Build Failure from Target Mismatch: The vote service in docker-compose.yaml specified target: dev, which caused the build to fail after removing the development stage. Removed the unnecessary target directive to streamline the configuration for production reuse.

![alt text](image-4.png)