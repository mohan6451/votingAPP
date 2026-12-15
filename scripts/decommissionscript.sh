#!/bin/bash

set -euo pipefail
trap 'echo "Error: Script failed at line $LINENO"; exit 1' ERR

build_dir="/d/votingApp/votingAPP"
cd "$build_dir"

echo "stopping docker compose stack..."
docker compose down


#stop and remove any leftover containers and images

containers=$(docker ps -aq)   #get all the container IDs (running or stopped)

if [[ -z "$containers" ]]; then
    echo "no running containers found, nothing to stop or remove"
else
    echo "containers found, stopping and removing them"
    docker stop $containers
    docker rm $containers
    echo "containers removed successfully"
fi

# remove docker images 

images=$(docker images -aq)  #get all the image IDs

if [[ -z "$images" ]]; then
    echo "no docker images found, nothing to remove"
else
    echo "docker images found, removing them"
    docker rmi $images
    echo "images removed successfully"
fi

echo "Decommissioning completed successfully."