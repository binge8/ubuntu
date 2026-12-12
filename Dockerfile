# 单一 Dockerfile：基础镜像由构建参数 BASE_IMAGE 传入，工作流矩阵按版本覆盖。
ARG BASE_IMAGE=ubuntu:26.04
FROM ${BASE_IMAGE}
LABEL maintainer="binge8 <b281688@163.com>"

ENV DEBIAN_FRONTEND=noninteractive

COPY --chmod=755 scripts/init.sh /

RUN apt-get update && apt-get -y upgrade && \
    apt-get install -y --no-install-recommends \
    openssh-server cron ca-certificates tini && \
    mkdir -p /var/run/sshd && \
    sed -ri 's/^#?PermitRootLogin\s+.*/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

EXPOSE 22

# tini 作为 PID 1 回收僵尸进程，init.sh 负责拉起 cron 与前台 sshd
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/init.sh"]
