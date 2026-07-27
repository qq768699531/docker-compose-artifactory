# docker-compose-artifactory

用于运行 JFrog Artifactory（CPP CE）+ PostgreSQL 的 Docker Compose 部署栈。

## 架构概览

- 服务：
  - `artifactory`（`releases-docker.jfrog.io/jfrog/artifactory-cpp-ce:latest`）
  - `postgres`（`postgres:15.6`）
- 网络：
  - `artifactory-network`（bridge）
- 数据持久化：
  - Artifactory 数据卷：`artifactory-data`
  - PostgreSQL 数据卷：`artifactory-postgres-data`
  - 文件存储/恢复数据主机挂载：`/mnt/fs/oral:/mnt/fs/oral`
- 挂载到 Artifactory 容器的运行配置：
  - `system.yaml`
  - `db.properties`
  - `master.key`
  - `join.key`

## 前置条件

- 已安装 Docker Engine（含 Compose 插件，支持 `docker compose`）
- 已安装 `openssl`（`./keygen.sh` 依赖）
- 在仓库根目录执行命令

## 快速开始（推荐）

```bash
./keygen.sh
docker compose up -d
```

Artifactory 访问地址：

- `http://localhost:8081`
- `http://localhost:8082`

## 配置约束

`system.yaml` 与 `db.properties` 中 PostgreSQL 相关配置必须保持同步：

- 数据库类型
- JDBC URL
- 用户名/密码
- 驱动类

JDBC URL 必须使用 Docker 服务发现主机名 `postgres`（`jdbc:postgresql://postgres:5432/artifactory`）。

如果移动以下文件，需要同步更新 `docker-compose.yml` 的 volume 映射：

- `system.yaml`
- `db.properties`
- `master.key`
- `join.key`

## 日常运维命令

校验 Compose 配置：

```bash
docker compose config
```

启动整套服务：

```bash
docker compose up -d
```

仅启动 PostgreSQL（用于定向检查）：

```bash
docker compose up -d postgres
```

查看 PostgreSQL 日志：

```bash
docker compose logs --tail=200 postgres
```

不重建容器的停止/启动：

```bash
docker compose stop
docker compose start
```

## 密钥生命周期规则

`./keygen.sh` 对 `master.key` 与 `join.key` 实施“成对生命周期”约束：

- 两个 key 都存在：保持不变（并执行 `chmod 600`）
- 两个 key 都不存在：同时创建
  - `master.key`：16 字节十六进制（`openssl rand -hex 16`）
  - `join.key`：32 字节十六进制（`openssl rand -hex 32`）
- 仅存在一个 key：立即失败，避免 key 与数据状态不一致

## 持久化与重置行为

- `docker compose down`：删除容器/网络，但保留命名卷。
- `docker compose down -v`：删除命名卷（清空 Artifactory/PostgreSQL 持久化数据）。
- key 文件位于仓库根目录主机文件系统，`down` 或 `down -v` 均不会删除。

## 单 key 不一致状态恢复

当 `master.key` / `join.key` 仅存在其一时，启动会被有意阻止。

恢复方式：

1. 恢复缺失 key，使原有 key 对完整。
2. 若不需要旧数据，重置卷与 key 后重新初始化：

```bash
docker compose down -v
rm -f master.key join.key
./keygen.sh
docker compose up -d
```
