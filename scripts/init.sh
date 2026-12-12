#!/bin/bash
set -e

# 首启：由环境变量初始化 root 密码；构建期不内置固定弱口令。
# 未设置 ROOT_PASSWORD 时保持密码锁定，仅允许 SSH Key 登录。
if [ -n "${ROOT_PASSWORD:-}" ]; then
  echo "root:${ROOT_PASSWORD}" | chpasswd
fi

# 后台启动定时任务
service cron start

# 前台运行 SSH 服务，保持容器常驻
exec /usr/sbin/sshd -D
