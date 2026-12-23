day 4:

built the terraform state file
understand the structure, uses of tfstate file, 
structure: provider, resources either by harshicrop or module, data modules. 

moved the statefile to remote. to remove the hurdle of single statefile using s3 bucket and statelock. 

built the bootstrap statefile in s3 and infra and moved the tf statefile to s3. 




# 🗳️ votingAPP — Containerized Microservices & DevOps Automation

A containerized 3-tier distributed voting application (`vote`, `worker`, `result`, `redis`, and `postgres`), hardened, optimized, and automated using industry DevOps best practices.

![Docker](https://shields.io)
![Bash](https://shields.io)
![PostgreSQL](https://shields.io)
![Redis](https://shields.io)

> **Building in Public:** Follow my daily progress and DevOps learnings for this project on [LinkedIn](https://www.linkedin.com/in/mohanrajuk/).

---

## 📑 Table of Contents
- [Architecture](#️-architecture)
- [Quick Start](#-quick-start)
- [Repository Strategy (3-Repo Policy)](#-repository-strategy-3-repo-policy)
- [Daily Build Log & Troubleshooting](#-daily-build-log--troubleshooting)
  - [Day 01: Project Setup & Docker Secrets](#day-01-project-setup-containerization--architecture-analysis)
  - [Day 02: Dockerfile & Compose Optimization](#day-02-dockerfile--compose-optimization)
  - [Day 03: Lifecycle Automation with Bash](#day-03-lifecycle-automation-with-bash-scripting--logging)
- [Acknowledgments](#-acknowledgments)

---

## 🏗️ Architecture

![Architecture Diagram](architecture.png)

* **Vote Frontend (`vote`):** Python web interface for casting votes, pushed into Redis.
* **In-Memory Queue (`redis`):** Decouples frontend traffic from database writes.
* **Background Worker (`worker`):** .NET service that consumes votes from Redis and writes to PostgreSQL.
* **Database (`postgres`):** Persistent storage secured with **Docker Secrets**.
* **Results Dashboard (`result`):** Node.js app displaying real-time vote counts.

---

## 🚀 Quick Start

### Prerequisites
* **Docker Engine** & **Docker Compose** installed
* **Linux / macOS / WSL2** (for running `.sh` automation scripts)

### 1. Clone & Configure Secrets
```bash
git clone https://github.com
cd votingAPP

# Create the PostgreSQL secret file required by Docker Compose
mkdir -p secrets
echo "your_secure_password" > secrets/postgres_password.txt
