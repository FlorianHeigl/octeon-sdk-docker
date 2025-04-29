cd /home/floh/octeon-sdk-docker &&
docker run -it  \
--name octeon-sdk \
-v /dev:/dev  \
-v /sys:/sys  \
-v $PWD/octeon-sdk-51:/usr/local/octeon-sdk  \
--network=host \
--tmpfs /run  \
--privileged  \
octeon-sdk:latest

