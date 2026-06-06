param(
  [Parameter(Mandatory = $true)][string]$BaseUrl,
  [Parameter(Mandatory = $true)][string]$ApiKey,
  [string]$Model = "gpt-4o-mini",
  [switch]$Stream
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$base = $BaseUrl.TrimEnd("/")
$headers = @{
  "Authorization" = "Bearer $ApiKey"
  "Content-Type" = "application/json"
}

$body = @{
  model = $Model
  messages = @(
    @{ role = "user"; content = "Reply with exactly: ok" }
  )
  stream = [bool]$Stream
} | ConvertTo-Json -Depth 8

$uri = "$base/v1/chat/completions"

if ($Stream) {
  $response = Invoke-WebRequest -Method Post -Uri $uri -Headers $headers -Body $body
  $response.Content
  exit 0
}

$response = Invoke-RestMethod -Method Post -Uri $uri -Headers $headers -Body $body
$response | ConvertTo-Json -Depth 20
