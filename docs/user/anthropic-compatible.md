# Claude/Anthropic 兼容调用说明

你不需要使用自己的 Anthropic Key，使用平台发给你的 API Key 即可。

## Base URL

```text
https://api.deepcoding.example.com
```

## Python 示例

```python
from anthropic import Anthropic

client = Anthropic(
    api_key="你的平台 API Key",
    base_url="https://api.deepcoding.example.com",
)

message = client.messages.create(
    model="claude-3-5-sonnet-latest",
    max_tokens=64,
    messages=[{"role": "user", "content": "Say ok"}],
)

print(message.content[0].text)
```

## curl 示例

```bash
curl https://api.deepcoding.example.com/v1/messages \
  -H "x-api-key: 你的平台 API Key" \
  -H "anthropic-version: 2023-06-01" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-3-5-sonnet-latest",
    "max_tokens": 64,
    "messages": [{"role": "user", "content": "Say ok"}]
  }'
```

## 流式请求

```bash
curl -N https://api.deepcoding.example.com/v1/messages \
  -H "x-api-key: 你的平台 API Key" \
  -H "anthropic-version: 2023-06-01" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-3-5-sonnet-latest",
    "max_tokens": 64,
    "stream": true,
    "messages": [{"role": "user", "content": "Say ok"}]
  }'
```

## 注意事项

- 模型名以平台展示为准。
- 请求头必须包含 `x-api-key` 和 `anthropic-version`。
- 成功请求会扣除余额。
- 内测期间如果遇到响应格式、流式中断或扣费异常，请把请求时间、模型名和错误信息发给管理员。
