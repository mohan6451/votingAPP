#stage-1
FROM python:3.15.3-alpine AS build
WORKDIR /app
COPY requirements.txt ./requirements.txt
RUN pip3 install --no-cache-dir --prefix=/requiredlib -r requirements.txt


#stage-2
FROM python:3.15.3-alpine 
LABEL project="voting_app" \
        component="vote" \
        createdBy="mohan"
RUN addgroup -S voter && adduser -S voter -G voter
RUN apk add --no-cache curl
WORKDIR /app
COPY --chown=voter:voter app.py ./
COPY --chown=voter:voter templates ./templates
COPY --chown=voter:voter static ./static
ENV PORT=4000 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
EXPOSE 4000
COPY --from=build /requiredlib /usr/local 
USER voter
CMD ["gunicorn", "app:app", "-b", "0.0.0.0:4000", "--log-file", "-", "--access-logfile", "-", "--workers", "4", "--keep-alive", "0"]



# # base defines a base stage that uses the official python runtime base image
# FROM python:3.11-slim AS base

# # Add curl for healthcheck
# RUN apt-get update && \
#     apt-get install -y --no-install-recommends curl && \
#     rm -rf /var/lib/apt/lists/*

# # Set the application directory
# WORKDIR /usr/local/app

# # Install our requirements.txt
# COPY requirements.txt ./requirements.txt
# RUN pip install --no-cache-dir -r requirements.txt

# # dev defines a stage for development, where it'll watch for filesystem changes
# FROM base AS dev
# RUN pip install watchdog
# ENV FLASK_ENV=development
# CMD ["python", "app.py"]

# # final defines the stage that will bundle the application for production
# FROM base AS final

# # Copy our code from the current folder to the working directory inside the container
# COPY . .

# # Make port 80 available for links and/or publish
# EXPOSE 80

# # Define our command to be run when launching the container
# CMD ["gunicorn", "app:app", "-b", "0.0.0.0:80", "--log-file", "-", "--access-logfile", "-", "--workers", "4", "--keep-alive", "0"]


