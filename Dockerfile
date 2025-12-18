#FROM sl:6
FROM quay.io/pypa/manylinux2010_x86_64 AS sl6-updated

# switch over to archive repo
RUN rm /etc/yum.repos.d/*.repo
COPY cern-sl6.repo /etc/yum.repos.d
RUN yum makecache fast

FROM sl6-updated AS sl6-packaging
# install perl for use by env-setup
RUN yum -y install perl 
# install helpers (screen for console wrapping)
RUN yum -y install pciutils strace screen

# fuer uboot und einige andere sachen
RUN yum -y install gcc libgnat gcc-gnat libmudflap-devel libgcc cpp gcc-c++ libgnat-devel libmudflap libstdc++-docs libstdc++ libgomp libstdc++-devel ccache

# fuer embedded rootfs (buildroot-a-like)
RUN yum -y install dosfstools e2fsprogs flex flex-devel gettext perl-IPC-Cmd texinfo xz-lzma-compat
# fuer diskimage etc.
# pigz und ccache, falls er nicht schon installiert ist (und so ist es wohl)
RUN yum -y install https://rpmfind.net/linux/dag/redhat/el6/en/x86_64/dag/RPMS/pigz-2.1.6-1.el6.rf.x86_64.rpm
# existiert nicht mehr
#RUN yum -y install ftp://ftp.icm.edu.pl/vol/rzm6/pbone/ftp5.gwdg.de/pub/opensuse/repositories/home:/netway:/epel/CentOS_6/x86_64/ccache-3.3.4-2.4.nw.el6.x86_64.rpm
# fuer iputils
RUN yum -y install https://dl.fedoraproject.org/pub/archive/epel/6/x86_64/Packages/n/ninja-build-1.7.2-3.el6.x86_64.rpm


# kernel
# sudo is installed and used by some scripts, but we _do_ run as root already
RUN yum -y install bc libuuid-devel ncurses-devel uuid-devel sudo wget

# install's done
RUN yum clean all

FROM sl6-packaging AS octeon-sdk-env
# das muss an einen SDK pfad, was tun?
#  buildtarget ordner
# wget -O /usr/local/octeon-sdk/linux/embedded_rootfs/storage/linuxptp-1.7.1.tgz 'https://master.dl.sourceforge.net/project/linuxptp/v1.7/linuxptp-1.7.1.tgz?viasf=1'
# es erwartet 1.7 aber 1.7.1 klingt besser. Makefile angepasst
# /usr/local/octeon-sdk/linux/embedded_rootfs/pkg_makefiles/linuxptp.mk



# /tftpboot sollte reingemounted werden
RUN mkdir /tftpboot

# add host tools to fixed location
# not possible for main image without already having a build
#COPY octeon-sdk-51/host /usr/local/Cavium_Networks/host
# point mount at SDK host directory
ENV PATH="$PATH:/usr/local/Cavium_Networks/host/bin"

# load recent firmware files
# not possible for main image without already having a build
#COPY firmware /root/firmware
RUN mkdir /build
COPY scripts/pull.sh /build/scripts/pull.sh

# This enables hardware access if a card was passed through
ENV OCTEON_REMOTE_PROTOCOL=PCI:0
ENV OCTEON_ROOT=/usr/local/octeon-sdk
ENV OCTEON_MODEL=CN23XX
# und . env-setup OCTEON_MODEL=CN23XX - beim start
# das alles dann am besten in screenrc haben, und wirklich einen screen dockern

# kernel buld braucht CFLAGS=-D_GNU_SOURCE - auch in SL6
ENV CFLAGS=-D_GNU_SOURCE

# No point in attaching to console since it will die on oct-remote-reset
#CMD [ "/usr/local/octeon-sdk/bin/oct-remote-console", "0" ]
#ENTRYPOINT ["tail", "-f", "/dev/null"]
ENTRYPOINT ["/bin/bash", "-c" ]
CMD ["echo", "success"]
