#!/bin/bash

service=("result" "vote" "worker")
user="mohan6451"
tag="v1"
for s in "${service[@]}"; do
    docker tag votingapp-"$s":latest $user/votingapp-"$s":$tag
    docker push $user/votingapp-"$s":$tag
done

