#! /usr/bin/env bash

cd /build
bash -vxeu
git clone https://gitlab-ci-token:${CI_JOB_TOKEN}@gitlab.int.tinker.site/octeon/octeon-sdk-docker.git
