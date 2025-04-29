cd /home/floh/octeon-sdk-docker &&
docker run -it  \
--name octeon-sdk \
-v /dev:/dev  \
-v /sys:/sys  \
-v $PWD/octeon-sdk-51:/usr/local/octeon-sdk  \
-v $PWD/tftpboot:/tftpboot  \
-v $PWD/firmware:/root/firmware  \
--network=host \
--tmpfs /run  \
--privileged  \
octeon-sdk:latest

