# 给应用仓库配好部署所需的 secrets（幂等，可重复执行）
#
#   .\scripts\onboard.ps1 -Repo zhaomaota97/focus-website
#
# 只用 3 个 secret：DEPLOY_HOST / DEPLOY_USER / DEPLOY_SSH_KEY
# 密钥文件默认取 ~/.ssh/focus-deploy_20261213，可用 -KeyPath 覆盖。

param(
    [Parameter(Mandatory = $true)][string]$Repo,
    [string]$Host_ = "47.102.218.59",
    [string]$User_ = "deploy",
    [string]$KeyPath = "$env:USERPROFILE\.ssh\focus-deploy_20261213"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $KeyPath)) {
    throw "找不到私钥: $KeyPath"
}

Write-Host "==> 校验仓库 $Repo" -ForegroundColor Cyan
gh repo view $Repo --json nameWithOwner | Out-Null
if ($LASTEXITCODE -ne 0) { throw "仓库不存在或无权限: $Repo" }

Write-Host "==> 写入 secrets" -ForegroundColor Cyan
gh secret set DEPLOY_HOST -R $Repo -b $Host_
gh secret set DEPLOY_USER -R $Repo -b $User_
gh secret set DEPLOY_SSH_KEY -R $Repo -f $KeyPath

Write-Host "==> 当前 secrets" -ForegroundColor Cyan
gh secret list -R $Repo

Write-Host ""
Write-Host "下一步：在仓库里创建 .github/workflows/deploy.yml" -ForegroundColor Yellow
Write-Host @"
name: deploy

on:
  push:
    branches: [main]
  workflow_dispatch:

jobs:
  deploy:
    uses: zhaomaota97/focus-infra/.github/workflows/deploy-app.yml@v1
    with:
      app: <应用名-kebab-case>
      domain: <域名,如 xxx.focus.beer>
    secrets: inherit
"@
