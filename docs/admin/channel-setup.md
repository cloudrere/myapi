# 渠道配置说明

## 管理后台基础设置

1. 首次登录后立即修改默认管理员密码。
2. 先关闭开放注册，只保留管理员手动创建用户。
3. 在系统设置里确认支付合规声明后，再启用兑换码、充值和订阅相关功能。
4. 设置站点域名、反向代理地址和日志保留策略。
5. 先创建一个测试用户和一个测试 API Key，用它完成所有冒烟测试。

## OpenAI 渠道

1. 在渠道管理里新增 OpenAI 或 OpenAI 兼容渠道。
2. 填入上游 Base URL 和上游 API Key。
3. 只启用准备售卖的模型，不要默认开放所有模型。
4. 配置模型倍率、分组倍率或动态计费表达式。
5. 用 `ops/new-api/scripts/smoke-openai.ps1` 验证普通响应和流式响应。

用户侧调用方式：

```text
Base URL: https://api.deepcoding.example.com/v1
Header: Authorization: Bearer <平台发给用户的 API Key>
```

## Claude/Anthropic 渠道

1. 在渠道管理里新增 Anthropic/Claude 渠道。
2. 上游地址默认使用 `https://api.anthropic.com`，除非你使用兼容供应商。
3. 上游 Key 只填在后台渠道里，不要写入前端、用户文档或公开仓库。
4. 启用准备售卖的 Claude 模型，并配置价格或倍率。
5. 用 `ops/new-api/scripts/smoke-anthropic.ps1` 验证 `/v1/messages` 普通响应。
6. 再加 `-Stream` 参数验证 Anthropic SSE 事件格式。

用户侧调用方式：

```text
Base URL: https://api.deepcoding.example.com
Header: x-api-key: <平台发给用户的 API Key>
Header: anthropic-version: 2023-06-01
Endpoint: POST /v1/messages
```

## 渠道运营规则

- 热门模型至少准备两个可切换的上游 Key 或渠道。
- 上游异常时先禁用渠道或调低优先级，不要直接删除历史渠道。
- 高价模型单独设置用户限速、Key 限速和余额门槛。
- 测试阶段只给少量用户开通 Claude 原生接口，等扣费和日志确认稳定后再扩大。
- 每次新增渠道后都要检查：请求成功、失败不乱扣费、usage 有记录、用户余额变化正确。
