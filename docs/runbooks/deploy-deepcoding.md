# deepcoding 部署手册

本文档用于把 `QuantumNous/new-api` 部署成名为 `deepcoding` 的收费 API 分发实例。上游项目名、Go module 和 Docker 镜像仍保持 `new-api`，实例名称通过 Docker Compose 项目名、节点名和后台 `SystemName` 设置。

## 1. 准备服务器

- 一台 Linux 服务器，建议 2C4G 起步。
- 已安装 Docker、Docker Compose plugin、Nginx。
- 一个准备给 API 使用的域名，例如 `api.deepcoding.example.com`，DNS 已解析到服务器公网 IP。

## 2. 上传部署目录

在服务器上准备目录：

```bash
sudo mkdir -p /opt/deepcoding
sudo chown -R "$USER":"$USER" /opt/deepcoding
```

从本机把 `ops/new-api` 目录上传到服务器的 `/opt/deepcoding`。Windows PowerShell 示例：

```powershell
scp -r E:\CodexProject\DeepApi\new-api\ops\new-api\* root@<server-ip>:/opt/deepcoding/
```

## 3. 配置 .env

在服务器执行：

```bash
cd /opt/deepcoding
cp .env.example .env
```

编辑 `.env`，至少替换这些值：

```env
API_DOMAIN=api.deepcoding.example.com
DB_PASSWORD=<long-random-password>
MYSQL_ROOT_PASSWORD=<long-random-root-password>
REDIS_PASSWORD=<long-random-redis-password>
SESSION_SECRET=<long-random-session-secret>
```

可以用下面命令生成随机密钥：

```bash
openssl rand -hex 32
```

## 4. 启动服务

```bash
cd /opt/deepcoding
docker compose --env-file .env -f docker-compose.yml up -d
docker compose --env-file .env -f docker-compose.yml ps
docker compose --env-file .env -f docker-compose.yml logs -f new-api
```

看到 `new-api`、`mysql`、`redis` 都处于运行状态后继续。

## 5. 配置 Nginx 和 HTTPS

先把 `nginx.conf` 里的 `server_name` 改成你的真实域名，然后加载：

```bash
sudo cp /opt/deepcoding/nginx.conf /etc/nginx/conf.d/deepcoding.conf
sudo nginx -t
sudo systemctl reload nginx
```

如果服务器使用 Certbot：

```bash
sudo certbot --nginx -d api.deepcoding.example.com
```

证书生效后，访问：

```text
https://api.deepcoding.example.com
```

## 6. 首次初始化和改名

首次打开页面会进入初始化流程，创建管理员账号。初始化后进入后台：

```text
System Settings -> Site 或 General -> System Information
```

把：

```text
System Name = deepcoding
Server Address = https://api.deepcoding.example.com
```

保存后刷新页面。邮件标题、登录页和前端展示名会使用 `deepcoding`。

## 7. 配置渠道和收费

1. 新增 OpenAI 或 OpenAI 兼容渠道，填上游 Base URL 和上游 Key。
2. 新增 Anthropic/Claude 渠道，默认上游地址使用 `https://api.anthropic.com`。
3. 只启用准备售卖的模型。
4. 设置模型价格、模型倍率、分组倍率和用户额度。
5. 用测试用户生成平台 API Key，不要直接用管理员账号做售卖测试。

## 8. 冒烟测试

Windows PowerShell 本地测试 OpenAI 兼容接口：

```powershell
.\ops\new-api\scripts\smoke-openai.ps1 `
  -BaseUrl https://api.deepcoding.example.com `
  -ApiKey <platform-api-key> `
  -Model gpt-4o-mini
```

测试 Anthropic 原生接口：

```powershell
.\ops\new-api\scripts\smoke-anthropic.ps1 `
  -BaseUrl https://api.deepcoding.example.com `
  -ApiKey <platform-api-key> `
  -Model claude-3-5-sonnet-latest
```

流式测试加 `-Stream`：

```powershell
.\ops\new-api\scripts\smoke-anthropic.ps1 `
  -BaseUrl https://api.deepcoding.example.com `
  -ApiKey <platform-api-key> `
  -Model claude-3-5-sonnet-latest `
  -Stream
```

## 9. 上线前必须确认

- 成功请求会扣测试用户余额。
- 失败请求不会乱扣费。
- Anthropic 非流式和流式 SSE 都能返回。
- 兑换码可以给测试用户充值。
- 上游 Key 没有出现在前端、文档、日志或公开仓库。
