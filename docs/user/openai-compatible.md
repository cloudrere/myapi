# OpenAI 兼容调用说明

你不需要使用自己的 OpenAI Key，使用平台发给你的 API Key 即可。

## Base URL

```text
https://api.deepcoding.example.com/v1
```

## Python 示例

```python
from openai import OpenAI

client = OpenAI(
    api_key="你的平台 API Key",
    base_url="https://api.deepcoding.example.com/v1",
)

response = client.chat.completions.create(
    model="gpt-4o-mini",
    messages=[{"role": "user", "content": "Say ok"}],
)

print(response.choices[0].message.content)
```

## curl 示例

```bash
curl https://api.deepcoding.example.com/v1/chat/completions \
  -H "Authorization: Bearer 你的平台 API Key" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-4o-mini",
    "messages": [{"role": "user", "content": "Say ok"}]
  }'
```

## 注意事项

- 模型名以平台展示为准。
- 成功请求会扣除余额。
- 如果请求失败但余额异常变化，请把请求时间、模型名和错误信息发给管理员。
- 不要把平台 API Key 写进前端代码、公开仓库或截图。
