# Claude/Anthropic 兼容性审计

## New API 基线

- 源码仓库：QuantumNous/new-api
- 仓库地址：https://github.com/QuantumNous/new-api
- Docker 镜像：`calciumion/new-api:latest`
- 当前审计 HEAD：`adc390c5fbc166a73d124eabed921e260d2a1ac1`
- 审计分支：`main`
- 审计时工作区：`main...origin/main`，未发现未提交变更
- 部署方式：优先 Docker 部署，必要时再 fork 源码二开
- 第一版数据库建议：MySQL 8.0
- 反向代理建议：Nginx 或 Caddy

## 合规提醒

- New API 使用 AGPLv3，修改后对外提供网络服务时需要确认 AGPLv3 义务。
- OpenAI、Anthropic 及其他上游 Key 必须确认允许代理、转售或商业分发。
- 面向公众提供生成式 AI 服务时，需要按所在地法规处理备案、内容安全、日志留存、实名或税务问题。

## 总体结论

源码审计显示，当前版本已经具备 Claude/Anthropic 原生接口的主要能力。第一版 MVP 不建议立即进入源码二开，建议先按 Docker 部署、后台配置渠道、创建测试用户和兑换码，然后用冒烟脚本做真实端到端验证。

注意：本报告是源码审计结论，尚未启动服务，也没有配置真实上游 Key，因此接口可用性、流式稳定性和扣费余额变化仍需实测确认。

## 兼容性检查表

| 检查项 | 源码结论 | 证据 |
| --- | --- | --- |
| `POST /v1/messages` 路由 | 源码通过 | `router/relay-router.go:88` 注册 `/messages`，`router/relay-router.go:89` 进入 `RelayFormatClaude` |
| `x-api-key` 用户鉴权 | 源码通过 | `middleware/auth.go:293` 检查 `/v1/messages` 和 `/v1/models`，`middleware/auth.go:295-297` 将 `x-api-key` 转为 Bearer token |
| `anthropic-version` 请求头 | 源码通过 | `relay/channel/claude/adaptor.go:85-89` 读取客户端头，缺省为 `2023-06-01` 并转发 |
| `anthropic-beta` 请求头 | 源码通过 | `relay/channel/claude/adaptor.go:73-79` 透传 `anthropic-beta` |
| Anthropic 原生请求体 | 源码通过 | `relay/channel/claude/adaptor.go:27-28` 的 `ConvertClaudeRequest` 直接返回原请求 |
| 上游 Anthropic URL | 源码通过 | `relay/channel/claude/adaptor.go:44-45` 默认请求 `<ChannelBaseUrl>/v1/messages` |
| 上游 API Key | 源码通过 | `relay/channel/claude/adaptor.go:82-90` 设置上游 `x-api-key = info.ApiKey` |
| 非流式原生响应 | 源码通过 | `relay/channel/claude/relay-claude.go:927-928` 在 `RelayFormatClaude` 下直接返回上游响应 body |
| 流式 SSE 事件格式 | 源码通过，待实测 | `relay/helper/common.go:69-72` 输出 `event:` 和 `data:`；`relay/channel/claude/relay-claude.go:787-818` 解析流并调用 `ClaudeChunkData` |
| usage 字段结构 | 源码通过 | `dto/claude.go:557-565` 定义 `input_tokens`、`output_tokens`、cache 相关 token |
| 非流式 usage 提取 | 源码通过 | `relay/channel/claude/relay-claude.go:908-917` 从 Anthropic usage 映射到内部 usage |
| 流式 usage 提取 | 源码通过，待实测 | `relay/channel/claude/relay-claude.go:728-755` 处理 `message_start` 和 `message_delta` usage |
| Anthropic 语义计费 | 源码通过 | `relay/channel/claude/relay-claude.go:731`、`:750`、`:854` 设置 `UsageSemantic = "anthropic"` |
| 预扣和结算 | 源码通过 | `service/billing.go:19-25` 创建预扣会话，`service/billing.go:34-75` 按实际额度结算 |
| 失败退预扣 | 源码通过，待实测 | `service/billing_session.go:82-90` 退款入口幂等，实际失败路径需端到端验证 |
| 成功请求扣费 | 源码通过 | `relay/claude_handler.go:221` 调用 `PostTextConsumeQuota`，`service/text_quota.go:369-373` 记录用量并结算 |
| 管理员兑换码 CRUD | 源码通过 | `router/api-router.go:295-304` 注册管理员兑换码路由 |
| 用户兑换码充值 | 源码通过 | `router/api-router.go:96-98` 用户充值入口，`controller/user.go:1106-1125` 调用兑换逻辑，`model/redemption.go:140-155` 增加用户 quota 并记录日志 |
| 后台渠道测试识别 Claude | 源码通过 | `controller/channel-test.go:201` 和 `controller/channel-test.go:222-223` 将 Anthropic endpoint 或 `/v1/messages` 识别为 Claude 格式 |

## 冒烟测试状态

| 测试项 | 状态 | 说明 |
| --- | --- | --- |
| OpenAI 非流式 | 待实测 | 需要部署服务、创建用户 Key、配置上游 OpenAI 渠道 |
| OpenAI 流式 | 待实测 | 使用 `smoke-openai.ps1 -Stream` |
| Claude 非流式 | 待实测 | 使用 `smoke-anthropic.ps1` |
| Claude 流式 SSE | 待实测 | 使用 `smoke-anthropic.ps1 -Stream`，检查是否返回 Anthropic `event:`/`data:` |
| 成功请求扣费 | 待实测 | 观察测试用户余额和请求日志 |
| 失败请求不乱扣 | 待实测 | 用错误模型名或禁用渠道触发失败后检查余额 |
| 兑换码充值 | 待实测 | 后台生成测试码，用户兑换后检查 quota |

## 下一步

1. 用 `ops/new-api/docker-compose.yml` 启动服务。
2. 登录后台，完成管理员密码、支付合规确认、渠道、模型和倍率配置。
3. 创建测试用户和平台 API Key。
4. 创建 1000 点测试兑换码并兑换。
5. 执行 OpenAI 和 Claude 冒烟脚本。
6. 只有实测失败并能定位到源码缺口时，才进入定向源码二开。
