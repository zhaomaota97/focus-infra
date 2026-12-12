# 给应用仓库配好部署所需的 secrets（幂等，可重复执行）
#
#   .\scripts\onboard.ps1 -Repo zhaomaota97/focus-website
#   .\scripts\onboard.ps1 -Repo zhaomaota97/other-app -AcrUsername zhaomaota@xxx
#
# 5 个 secret：DEPLOY_HOST / DEPLOY_USER / DEPLOY_SSH_KEY / ACR_USERNAME / ACR_PASSWORD
# 部署密钥默认取 ~/.ssh/focus-deploy_20261213，可用 -KeyPath 覆盖。
# ACR 账号密码不传就会交互式提示（不会写进任何文件）。

param(
    [Parameter(Mandatory = $true)][string]$Repo,
    [string]$Host_ = "47.102.218.59",
    [string]$User_ = "deploy",
    [string]$KeyPath = "$env:USERPROFILE\.ssh\focus-deploy_20261213",
    [string]$AcrUsername,
    [string]$AcrPassword
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $KeyPath)) {
    throw "找不到私钥: $KeyPath"
}

if (-not $AcrUsername) { $AcrUsername = Read-Host "阿里云 ACR 用户名" }
if (-not $AcrPassword) {
    $sec = Read-Host "阿里云 ACR 固定密码" -AsSecureString
    $AcrPassword = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
}

Write-Host "==> 校验仓库 $Repo" -ForegroundColor Cyan
gh repo view $Repo --json nameWithOwner | Out-Null
if ($LASTEXITCODE -ne 0) { throw "仓库不存在或无权限: $Repo" }

Write-Host "==> 写入 secrets" -ForegroundColor Cyan
gh secret set DEPLOY_HOST -R $Repo -b $Host_
gh secret set DEPLOY_USER -R $Repo -b $User_
gh secret set DEPLOY_SSH_KEY -R $Repo -f $KeyPath
gh secret set ACR_USERNAME -R $Repo -b $AcrUsername
gh secret set ACR_PASSWORD -R $Repo -b $AcrPassword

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
