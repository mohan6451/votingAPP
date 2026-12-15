# votingAPP
it consists of the code. all the three microserives files. 


1. I created the empty repo "votingAPP" in git and linked it to my workspace. using commands

git init -b main   # to initiate and create main branch
git add .           # adding all the files to stagging area
git commit -m "sharing all my code and worked files"    #commiting all the code to local repo
git remote add origin <repo link>       #adding remote repo link to this local repo
git push -u origin main         # to push code to the remote repo. 


Day 01 & 02 — Dockerizing the Example Voting App: From Hardcoded Secrets to Secure Compose

What I did
1. Cloned dockersamples/example-voting-app and got the full stack running locally: vote, worker, result, PostgreSQL, redis.
2. I hardocded credentials moved to the secrets. 
3. updated the healthcheck scripts.
4. optimized the dockerfile


The friction points (and fixes)

Issue	|   Fix
Missed the healthcheck service when copying files (only moved vote/worker/result)	|   Copied the healthcheck service from repo — services depend on it via depends_on: condition: service_healthy
DB credentials hardcoded in docker-compose.yml  |   Moved to Docker secrets (db_password.txt, db_user.txt)
Healthcheck couldn't read secrets at runtime	|   Updated healthcheck script to source credentials from /run/secrets/ — container now passes healthy

Result: All 5 services green, secrets out of source control, healthchecks actually healthy.

Architecture
Running stack

What this taught me

Secrets in compose are only mounted at /run/secrets/ — every consumer (app, healthcheck, init scripts) must read from there
depends_on: condition: service_healthy only works when the dependency actually reports healthy
Easy to miss a service when cherry-picking from a repo — docker compose config would've caught the missing dependency



