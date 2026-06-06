param(
  [Parameter(Mandatory = $true)][string]$BaseUrl,
  [Parameter(Mandatory = $true)][string]$ApiKey,
  [string]$Model = "claude-3-5-sonnet-latest",
  [switch]$Stream
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$base = $BaseUrl.TrimEnd("/")
$headers = @{
  "x-api-key" = $ApiKey
  "anthropic-version" = "2023-06-01"
  "Content-Type" = "application/json"
}

$body = @{
  model = $Model
  max_tokens = 32
  messages = @(
    @{ role = "user"; content = "Reply with exactly: ok" }
  )
  stream = [bool]$Stream
} | ConvertTo-Json -Depth 8

$uri = "$base/v1/messages"

if ($Stream) {
  $response = Invoke-WebRequest -Method Post -Uri $uri -Headers $headers -Body $body
  $response.Content
  exit 0
}

$response = Invoke-RestMethod -Method Post -Uri $uri -Headers $headers -Body $body
$response | ConvertTo-Json -Depth 20
