<#
.SYNOPSIS
  Rayu-Working 开发环境盘点（只读采集 + 生成 data/dev-env.json 与 DEV_ENV.md）。

.DESCRIPTION
  - 只读取本机信息，不修改任何系统 / 软件配置。
  - 严格脱敏：配置文件只提取 model / provider / base_url / sandbox 等非敏感字段；
    MCP 配置只记录服务名、命令、参数、端口；任何 key / token / secret / password 一律不写入。
  - 写入前对输出做密钥正则扫描，命中则拒绝写入。
  - 与上一份 data/dev-env.json 对比，把变化追加到 history（更新日志）。
  - 可选 -DiaryDate：把「## 开发环境清单」小节写入 / 更新 diary/<日期>.md 并重建 manifest.json。

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File D:\AI\rayu-daily\tools\audit-rayu-working-env.ps1
  powershell -ExecutionPolicy Bypass -File D:\AI\rayu-daily\tools\audit-rayu-working-env.ps1 -DiaryDate 2026-12-18
  powershell -ExecutionPolicy Bypass -File D:\AI\rayu-daily\tools\audit-rayu-working-env.ps1 -DiaryDate today -Commit -Push
#>
[CmdletBinding()]
param(
  [string]$RepoRoot = '',
  [string]$DiaryDate = '',
  [switch]$NoDiaryProjects,
  [switch]$Commit,
  [switch]$Push
)

$ErrorActionPreference = 'Continue'
if (-not $RepoRoot) {
  $here = Split-Path -Parent $MyInvocation.MyCommand.Path
  $RepoRoot = Split-Path -Parent $here
}
$DataDir = Join-Path $RepoRoot 'data'
$JsonPath = Join-Path $DataDir 'dev-env.json'
$MdPath = Join-Path $RepoRoot 'DEV_ENV.md'
$StandingPath = Join-Path $RepoRoot 'tools\dev-env-standing.json'
$SiteBase = 'https://keepline.github.io/rayu-daily/'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function NowSh { [System.TimeZoneInfo]::ConvertTimeBySystemTimeZoneId([DateTime]::UtcNow, 'China Standard Time') }
function ReadText($p) { if (Test-Path -LiteralPath $p) { [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) } else { $null } }
function WriteText($p, $t) { [IO.File]::WriteAllText($p, $t, $Utf8NoBom) }

function NewItem {
  param([string]$Name, [string]$Value, [string]$Path = '', [string]$Note = '', [string]$Status = '')
  $o = [ordered]@{ name = $Name; value = "$Value" }
  if ($Path) { $o.path = $Path }
  if ($Note) { $o.note = $Note }
  if ($Status) { $o.status = $Status }
  [pscustomobject]$o
}

function FirstLine($exe, $cliArgs) {
  try {
    $out = & $exe @cliArgs 2>&1 | ForEach-Object { "$_" } | Where-Object { $_.Trim() } | Select-Object -First 1
    return "$out".Trim()
  } catch { return '' }
}

function CmdInfo($name) {
  $c = Get-Command $name -All -ErrorAction SilentlyContinue | Where-Object { $_.CommandType -in 'Application', 'ExternalScript' } | Select-Object -First 1
  if ($c) { $c.Source } else { $null }
}

$uninstall = Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
  'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
  Where-Object { $_.DisplayName }

function UninstVer([string]$pattern) {
  $m = $uninstall | Where-Object { $_.DisplayName -match $pattern } | Select-Object -First 1
  if ($m) { "$($m.DisplayVersion)" } else { $null }
}
function ExeVer($p) { if ($p -and (Test-Path -LiteralPath $p)) { (Get-Item -LiteralPath $p).VersionInfo.ProductVersion } else { $null } }

# ---------------- 1. 硬件与系统 ----------------
$hw = @()
$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$hw += NewItem '主机名' $env:COMPUTERNAME
$hw += NewItem '操作系统' ("{0} {1} (build {2}.{3}, {4})" -f $os.Caption, $cv.DisplayVersion, $os.BuildNumber, $cv.UBR, $os.OSArchitecture)
$hw += NewItem '整机' ("{0} {1}" -f $cs.Manufacturer, $cs.Model)
foreach ($cpu in Get-CimInstance Win32_Processor) {
  $hw += NewItem 'CPU' ("{0} · {1} 核 / {2} 线程" -f $cpu.Name.Trim(), $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors)
}
$hw += NewItem '内存' ("{0} GB" -f [math]::Round($cs.TotalPhysicalMemory / 1GB, 1))
$nvsmi = CmdInfo 'nvidia-smi'
if (-not $nvsmi -and (Test-Path 'C:\Windows\System32\nvidia-smi.exe')) { $nvsmi = 'C:\Windows\System32\nvidia-smi.exe' }
if ($nvsmi) {
  $g = (& $nvsmi --query-gpu=name,driver_version,memory.total --format=csv,noheader 2>$null | Select-Object -First 1)
  $cuda = ((& $nvsmi 2>$null) | Select-String 'CUDA (UMD )?Version:\s*([\d\.]+)' | Select-Object -First 1)
  $cudaV = if ($cuda) { $cuda.Matches[0].Groups[2].Value } else { '' }
  if ($g) {
    $parts = "$g".Split(',') | ForEach-Object { $_.Trim() }
    $hw += NewItem 'GPU（NVIDIA）' ("{0} · 驱动 {1} · 显存 {2}{3}" -f $parts[0], $parts[1], $parts[2], $(if ($cudaV) { " · CUDA $cudaV" } else { '' })) 'nvidia-smi'
  }
}
foreach ($gpu in Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'NVIDIA' }) {
  $hw += NewItem ("显示适配器 · {0}" -f $gpu.Name) ("驱动 {0}" -f $gpu.DriverVersion)
}
foreach ($d in Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3') {
  $hw += NewItem ("磁盘 {0}" -f $d.DeviceID) ("{0} GB · 可用 {1} GB{2}" -f [math]::Round($d.Size / 1GB), [math]::Round($d.FreeSpace / 1GB), $(if ($d.VolumeName) { " · $($d.VolumeName)" } else { '' }))
}
foreach ($ip in Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254*' -and $_.InterfaceAlias -notmatch 'vEthernet|Default Switch' }) {
  $hw += NewItem ("IPv4 · {0}" -f $ip.InterfaceAlias) $ip.IPAddress
}
$scheme = (powercfg /getactivescheme 2>$null) -join ' '
if ($scheme -match '\((.+)\)') { $hw += NewItem '电源计划' $Matches[1] }
function AcIndex($sub, $set) {
  $lines = @((powercfg /q SCHEME_CURRENT $sub $set 2>$null) | Where-Object { "$_" -match '0x[0-9a-fA-F]+' })
  if ($lines.Count -ge 2) { $m = [regex]::Matches("$($lines[$lines.Count-2])", '0x[0-9a-fA-F]+'); return [Convert]::ToInt32($m[$m.Count - 1].Value, 16) }
  return $null
}
function FmtSec($s) { if ($null -eq $s) { '未知' } elseif ($s -eq 0) { '从不' } else { "{0} 分钟" -f [math]::Round($s / 60) } }
$sleep = AcIndex 'SUB_SLEEP' 'STANDBYIDLE'
$hib = AcIndex 'SUB_SLEEP' 'HIBERNATEIDLE'
$disp = AcIndex 'SUB_VIDEO' 'VIDEOIDLE'
$hw += NewItem '锁屏保活（交流电）' ("睡眠：{0} · 休眠：{1} · 显示器关闭：{2}" -f (FmtSec $sleep), (FmtSec $hib), (FmtSec $disp)) '' '2026-12-17 起为锁屏保活关闭交流电睡眠/休眠，显示器 15 分钟熄屏'

# ---------------- 2. 订阅与 AI / 模型配置（脱敏） ----------------
$subs = @()
if (Test-Path -LiteralPath $StandingPath) {
  $standing = (ReadText $StandingPath) | ConvertFrom-Json
  foreach ($s in $standing.items) { $subs += NewItem $s.name $s.value $s.path $s.note $s.status }
} else {
  $subs += NewItem '长期规则' '未找到 tools/dev-env-standing.json' '' '' 'missing'
}

# Codex CLI config.toml（只取非敏感字段）
$codexCfg = 'C:\Users\shenyu\.codex\config.toml'
$ct = ReadText $codexCfg
if ($ct) {
  $headLines = @()
  foreach ($l in ($ct -split '\r?\n')) { if ($l -match '^\s*\[') { break }; $headLines += $l }
  function TomlVal($lines, $key) { $m = $lines | Where-Object { $_ -match "^\s*$key\s*=\s*(.+)$" } | Select-Object -First 1; if ($m -and $m -match "^\s*$key\s*=\s*(.+)$") { $Matches[1].Trim().Trim('"').Trim("'") } else { $null } }
  $cm = TomlVal $headLines 'model'
  $cr = TomlVal $headLines 'model_reasoning_effort'
  $cp = TomlVal $headLines 'model_provider'
  $sbx = $null
  if ($ct -match '(?ms)^\[windows\](.*?)(^\[|\z)') { $sbx = TomlVal ($Matches[1] -split '\r?\n') 'sandbox' }
  $codexMcp = [regex]::Matches($ct, '(?m)^\[mcp_servers\.([^\]\.]+)\]') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
  $val = "model = $cm" + $(if ($cr) { " · reasoning = $cr" } else { '' }) + " · provider = " + $(if ($cp) { $cp } else { '默认（OpenAI / ChatGPT 登录）' }) + $(if ($sbx) { " · windows sandbox = $sbx" } else { '' })
  $subs += NewItem 'Codex 配置（config.toml）' $val $codexCfg ("Codex 内 MCP：" + ($codexMcp -join '、')) 'configured'
} else {
  $subs += NewItem 'Codex 配置（config.toml）' '未找到' $codexCfg '' 'missing'
}

# Hermes
$hermesCfgs = @('C:\Users\shenyu\.hermes\config.yaml', 'C:\Users\shenyu\AppData\Local\hermes\config.yaml')
foreach ($hc in $hermesCfgs) {
  $ht = ReadText $hc
  if (-not $ht) { continue }
  $lines = $ht -split '\r?\n'
  $inModel = $false; $hm = $null; $hp = $null; $hb = $null
  foreach ($l in $lines) {
    if ($l -match '^model\s*:\s*(.*)$') { $inModel = $true; if ($Matches[1].Trim()) { $hm = $Matches[1].Trim() }; continue }
    if ($l -match '^\S') { $inModel = $false }
    if ($inModel) {
      if ($l -match '^\s+default\s*:\s*(.+)$') { $hm = $Matches[1].Trim().Trim('"').Trim("'") }
      if ($l -match '^\s+provider\s*:\s*(.+)$') { $hp = $Matches[1].Trim().Trim('"').Trim("'") }
      if ($l -match '^\s+base_url\s*:\s*(.+)$') { $hb = $Matches[1].Trim().Trim('"').Trim("'") }
    }
  }
  if ($hm -or $hp -or $hb) {
    $subs += NewItem 'Hermes Agent 模型配置' ("default = $hm · provider = $hp · base_url = $hb") $hc '仅记录模型 / 提供方 / Base URL，密钥不读取' 'configured'
    break
  }
}

# GitHub
$gh = CmdInfo 'gh'
$ghStatus = 'unknown'
if ($gh) {
  $gs = (& $gh auth status 2>&1 | ForEach-Object { "$_" }) -join ' '
  if ($gs -match 'account\s+(\S+)') { $ghStatus = "已登录：$($Matches[1])" }
  elseif ($gs -match 'not logged in') { $ghStatus = 'gh CLI 未登录（git 推送走 Git Credential Manager）' }
}
$gitName = (git config --global user.name 2>$null)
$subs += NewItem 'GitHub' ("gh：$ghStatus · git user.name = $gitName") 'https://github.com/keepline' '' ''
$subs += NewItem 'Cursor Origin' '命名空间 kunpo（活跃仓库如 kunpo/ai-brief）' 'https://cursor.com/codebase/kunpo' '来自长期记录，未在本机校验' ''
$ts = CmdInfo 'tailscale'
if ($ts) {
  $tss = (& $ts status --self --peers=false 2>&1 | ForEach-Object { "$_" } | Select-Object -First 1)
  if ("$tss" -match '^(\S+)\s+(\S+)') { $subs += NewItem 'Tailscale' ("节点 $($Matches[2]) · $($Matches[1])") $ts '' 'connected' }
}

# ---------------- 3. CLI 与运行时 ----------------
$cli = @()
$cliDefs = @(
  @{ n = 'codex'; a = @('--version') }, @{ n = 'agy'; a = @('--version') }, @{ n = 'gh'; a = @('--version') },
  @{ n = 'git'; a = @('--version') }, @{ n = 'git-lfs'; a = @('--version') }, @{ n = 'node'; a = @('--version') },
  @{ n = 'npm'; a = @('--version') }, @{ n = 'pnpm'; a = @('--version') }, @{ n = 'python'; a = @('--version') },
  @{ n = 'py'; a = @('--version') }, @{ n = 'uv'; a = @('--version') }, @{ n = 'uvx'; a = @('--version') },
  @{ n = 'hermes'; a = @('--version') }, @{ n = 'tailscale'; a = @('version') }, @{ n = 'ffmpeg'; a = @('-version') },
  @{ n = 'docker'; a = @('--version') }, @{ n = 'wsl'; a = @('--version') }, @{ n = 'claude'; a = @('--version') },
  @{ n = 'ollama'; a = @('--version') }, @{ n = 'tripo-cli'; a = @('--version') }
)
foreach ($d in $cliDefs) {
  $src = CmdInfo $d.n
  if (-not $src -and $d.n -eq 'agy' -and (Test-Path 'C:\Users\shenyu\AppData\Local\agy\bin\agy.exe')) { $src = 'C:\Users\shenyu\AppData\Local\agy\bin\agy.exe' }
  if (-not $src) { $cli += NewItem $d.n '未安装 / 不在 PATH' '' '' 'missing'; continue }
  $v = ''
  if ($d.n -eq 'wsl') {
    $v = (((& $src --version 2>&1 | ForEach-Object { "$_" }) -join ' ') -replace "\x00", '' -replace '\s+', ' ').Trim()
  } elseif ($d.n -eq 'ollama') {
    $v = "已安装 " + (UninstVer '^Ollama')
  } else {
    $v = FirstLine $src $d.a
  }
  if ($d.n -eq 'npm' -and $v -notmatch '^\d') { $v = FirstLine 'npm.cmd' @('--version') }
  if ($d.n -eq 'pnpm' -and $v -notmatch '^\d') { $v = FirstLine 'pnpm.cmd' @('--version') }
  if ($d.n -eq 'git-lfs') { $v = ($v -replace '\s*\(.*$', '') }
  $note = ''
  if ($d.n -eq 'agy') { $note = 'Google Antigravity CLI（不在 PATH，位于 %LOCALAPPDATA%\agy\bin）' }
  if ($d.n -eq 'python') {
    $all = Get-Command python -All -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch 'WindowsApps' } | ForEach-Object { "$($_.Source) → $((FirstLine $_.Source @('--version')))" }
    $note = ($all -join '；')
  }
  if ($d.n -eq 'docker') { $note = 'Docker Desktop ' + (UninstVer '^Docker Desktop') + '（守护进程未运行时仅显示客户端版本）' }
  if ($d.n -eq 'wsl') {
    $dist = (((& $src -l -v 2>&1 | ForEach-Object { "$_" }) -join ' ') -replace "\x00", '' -replace '\s+', ' ').Trim()
    $note = '发行版：' + $dist
  }
  if ($d.n -eq 'hermes') {
    $others = Get-Command hermes -All -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Source) → $((FirstLine $_.Source @('--version')))" }
    $note = ($others -join '；')
  }
  $cli += NewItem $d.n $v $src $note 'installed'
}
$cli += NewItem 'tripo-cli（Grok Bot 云端 box）' 'tripo-cli 0.11.6（npm 全局，box 侧）' '/home/box/.local/lib/node_modules/tripo-cli' '不在 Rayu-Working 本机；按 2026-12-18 规则，3D 生成优先用 Tripo Studio 网页端订阅积分' 'box-only'

# ---------------- 4. 创作与开发软件 ----------------
$soft = @()
$blenderVers = @()
$roots = @('C:\Program Files\Blender Foundation')
foreach ($r in $roots) {
  if (Test-Path -LiteralPath $r) {
    foreach ($dir in Get-ChildItem -LiteralPath $r -Directory) {
      $exe = Join-Path $dir.FullName 'blender.exe'
      if (Test-Path -LiteralPath $exe) { $blenderVers += [pscustomobject]@{ dir = $dir.Name; exe = $exe; ver = (FirstLine $exe @('--version')) } }
    }
  }
}
foreach ($r in @('C:\Program Files', 'D:\', 'E:\', 'C:\Users\shenyu\AppData\Local\Programs')) {
  Get-ChildItem -LiteralPath $r -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '(?i)^blender' -and $_.FullName -notmatch 'Blender Foundation$' } | ForEach-Object {
    $exe = Get-ChildItem -LiteralPath $_.FullName -Filter blender.exe -Recurse -Depth 2 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($exe -and -not ($blenderVers.exe -contains $exe.FullName)) { $blenderVers += [pscustomobject]@{ dir = $_.Name; exe = $exe.FullName; ver = (FirstLine $exe.FullName @('--version')) } }
  }
}
$has53 = $false
foreach ($b in $blenderVers) {
  if ($b.ver -match 'Blender\s+(\d+)\.(\d+)') {
    $maj = [int]$Matches[1]; $min = [int]$Matches[2]
    if ($maj -gt 5 -or ($maj -eq 5 -and $min -ge 3)) { $has53 = $true }
  }
  $prof = $null
  if ($b.ver -match 'Blender\s+(\d+\.\d+)') { $prof = Join-Path $env:APPDATA ("Blender Foundation\Blender\" + $Matches[1]) }
  $plugins = @()
  if ($prof -and (Test-Path -LiteralPath $prof)) {
    $cm = Join-Path $prof 'scripts\addons\blender_mcp.py'
    if (Test-Path -LiteralPath $cm) {
      $mv = ''
      $m = Select-String -LiteralPath $cm -Pattern '"version"\s*:\s*\(([^)]*)\)' | Select-Object -First 1
      if ($m) { $mv = ($m.Matches[0].Groups[1].Value -replace '\s', '') -replace ',', '.' }
      $plugins += "社区版 blender_mcp.py v$mv"
    }
    $lm = Join-Path $prof 'extensions\lab_blender_org\mcp\blender_manifest.toml'
    if (Test-Path -LiteralPath $lm) {
      $lv = (Select-String -LiteralPath $lm -Pattern '^version\s*=\s*"([^"]+)"' | Select-Object -First 1)
      $lvs = if ($lv) { $lv.Matches[0].Groups[1].Value } else { '' }
      $plugins += "官方 Lab MCP bl_ext.lab_blender_org.mcp $lvs"
    }
  }
  $soft += NewItem ("Blender · " + $b.dir) $b.ver $b.exe ("MCP 插件：" + $(if ($plugins.Count) { $plugins -join '；' } else { '未发现' })) 'installed'
}
$soft += NewItem 'Blender 5.3+' $(if ($has53) { '已安装' } else { '尚未安装（当前最高 ' + (($blenderVers | ForEach-Object { $_.ver } | Sort-Object | Select-Object -Last 1)) + '）' }) '' '2026-12-18 起长期规则：Blender 默认使用 5.3 及以上版本' $(if ($has53) { 'installed' } else { 'missing' })

# Unity / Tuanjie
$hubV = UninstVer '^Unity Hub'
if ($hubV) { $soft += NewItem 'Unity Hub' $hubV 'C:\Program Files\Unity Hub' '' 'installed' }
$unityExes = @(Get-ChildItem 'C:\Program Files\Unity\Hub\Editor\*\Editor\Unity.exe', 'C:\Program Files\Unity*\Editor\Unity.exe', 'D:\Unity\*\Editor\Unity.exe' -ErrorAction SilentlyContinue) | Sort-Object FullName -Unique
foreach ($u in $unityExes) { $soft += NewItem ("Unity Editor · " + $u.Directory.Parent.Name) $u.VersionInfo.ProductVersion $u.FullName '' 'installed' }
$thV = UninstVer '^Tuanjie Hub'
if ($thV) { $soft += NewItem 'Tuanjie Hub（团结引擎）' $thV 'C:\Program Files\Tuanjie Hub' '' 'installed' }
foreach ($t in @(Get-ChildItem 'C:\Program Files\Tuanjie\Hub\Editor\*\Editor\Tuanjie.exe', 'C:\Program Files\Tuanjie*\Editor\Tuanjie.exe' -ErrorAction SilentlyContinue) | Sort-Object FullName -Unique) {
  $soft += NewItem ("Tuanjie Editor · " + $t.Directory.Parent.Name) $t.VersionInfo.ProductVersion $t.FullName '' 'installed'
}
$tcV = UninstVer '^Tuanjie Cowork'
if ($tcV) { $soft += NewItem 'Tuanjie Cowork' $tcV 'C:\Users\shenyu\AppData\Local\Programs\Tuanjie Cowork' '提供 tuanjie / unity-mcp 服务' 'installed' }

# 3D / DCC
foreach ($h in Get-ChildItem 'C:\Program Files\Side Effects Software' -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^Houdini \d' }) {
  $soft += NewItem 'Houdini' $h.Name $h.FullName '' 'installed'
}
$zb = UninstVer '^ZBrush'; if ($zb) { $soft += NewItem 'ZBrush' $zb 'C:\Program Files\Maxon ZBrush 2024' '' 'installed' }
$cvf = 'D:\AI\ComfyUI_windows_portable\ComfyUI\comfyui_version.py'
if (Test-Path -LiteralPath $cvf) {
  $cvv = (Select-String -LiteralPath $cvf -Pattern '__version__\s*=\s*"([^"]+)"' | Select-Object -First 1)
  $soft += NewItem 'ComfyUI（Windows portable）' $(if ($cvv) { $cvv.Matches[0].Groups[1].Value } else { '已安装' }) 'D:\AI\ComfyUI_windows_portable' '' 'installed'
}
$others = @(
  @{ n = 'Cinema 4D 2026'; p = '^Maxon Cinema 4D 2026' }, @{ n = 'Redshift'; p = '^Redshift' }, @{ n = 'Nuke'; p = '^Nuke ' },
  @{ n = 'Substance 3D Painter'; p = '^Adobe Substance 3D Painter' }, @{ n = 'Substance 3D Designer'; p = '^Adobe Substance 3D Designer' },
  @{ n = 'Plasticity'; p = '^Plasticity' }, @{ n = 'SketchUp 2025'; p = '^SketchUp 2025' },
  @{ n = 'Photoshop'; p = '^Adobe Photoshop' }, @{ n = 'Illustrator'; p = '^Adobe Illustrator' },
  @{ n = 'After Effects 2026'; p = '^Adobe After Effects 2026' }, @{ n = 'Premiere Pro'; p = '^Adobe Premiere Pro' },
  @{ n = 'DaVinci Resolve'; p = '^DaVinci Resolve$' }, @{ n = 'AutoCAD 2026'; p = '^Autodesk AutoCAD 2026' },
  @{ n = 'Revit 2026'; p = '^Autodesk Revit 2026' }, @{ n = 'Bambu Studio'; p = '^Bambu Studio' }
)
foreach ($o in $others) { $v = UninstVer $o.p; if ($v) { $soft += NewItem $o.n $v '' '' 'installed' } }

# IDE 与系统工具
$ides = @(
  @{ n = 'Cursor'; exe = 'C:\Program Files\cursor\Cursor.exe'; p = '^Cursor$' },
  @{ n = 'VS Code'; exe = 'C:\Users\shenyu\AppData\Local\Programs\Microsoft VS Code\Code.exe'; p = '^Microsoft Visual Studio Code' },
  @{ n = 'Obsidian'; exe = 'C:\Program Files\Obsidian\Obsidian.exe'; p = '^Obsidian' },
  @{ n = 'Orca'; exe = 'C:\Users\shenyu\AppData\Local\Programs\orca\Orca.exe'; p = '^Orca$' },
  @{ n = 'Google Antigravity（桌面）'; exe = 'C:\Users\shenyu\AppData\Local\Programs\antigravity\Antigravity.exe'; p = '^Antigravity \d' },
  @{ n = 'DualMeter（额度挂件）'; exe = 'C:\Users\shenyu\AppData\Local\Programs\DualMeter\DualMeter.exe'; p = '^DualMeter' }
)
foreach ($i in $ides) {
  $v = ExeVer $i.exe; $path = $i.exe
  if (-not $v) { $v = UninstVer $i.p; $path = '' }
  if ($v) {
    $note = ''
    if ($i.n -like 'DualMeter*') {
      $run = Get-Process -Name DualMeter -ErrorAction SilentlyContinue
      $auto = Test-Path (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup\DualMeter.lnk')
      $note = $(if ($run) { '运行中' } else { '未运行' }) + ' · 开机自启：' + $(if ($auto) { '是' } else { '否' })
    }
    if ($i.n -eq 'Orca') { $uo = UninstVer '^Orca$'; if ($uo) { $note = "安装包版本 $uo" } }
    $soft += NewItem $i.n $v $path $note 'installed'
  }
}
foreach ($o in @(
  @{ n = 'Antigravity Tools'; p = '^Antigravity Tools' }, @{ n = 'Claude（桌面）'; p = '^Claude$' }, @{ n = 'LM Studio'; p = '^LM Studio' },
  @{ n = 'Ollama'; p = '^Ollama' }, @{ n = 'Visual Studio 生成工具 2022'; p = '^Visual Studio 生成工具 2022' },
  @{ n = '微信开发者工具'; p = '^微信开发者工具' }, @{ n = '火绒终端安全'; p = '^火绒' }, @{ n = 'Docker Desktop'; p = '^Docker Desktop' },
  @{ n = 'WSL'; p = '^Windows Subsystem for Linux' }, @{ n = 'Grok Bot（桌面）'; p = '^Grok Bot' }
)) { $v = UninstVer $o.p; if ($v) { $soft += NewItem $o.n $v '' '' 'installed' } }

# ---------------- 5. MCP 服务 ----------------
$mcp = @()
foreach ($mf in @('C:\Users\shenyu\.cursor\mcp.json', 'D:\AI\cursor\blender_MCP\.cursor\mcp.json')) {
  $t = ReadText $mf
  if (-not $t) { $mcp += NewItem $mf '未找到' $mf '' 'missing'; continue }
  try { $j = $t | ConvertFrom-Json } catch { $mcp += NewItem $mf '解析失败' $mf '' 'error'; continue }
  foreach ($srv in $j.mcpServers.PSObject.Properties) {
    $cfg = $srv.Value
    $argv = @($cfg.args) | ForEach-Object { "$_" } | Where-Object { $_ -notmatch '(?i)(key|token|secret|password)=' }
    $ports = [regex]::Matches((($cfg.command, $argv, $cfg.url) -join ' '), '(?<!\d)(\d{4,5})(?!\d)') | ForEach-Object { $_.Groups[1].Value } | Where-Object { [int]$_ -ge 1024 } | Sort-Object -Unique
    $desc = "$($cfg.command) " + ($argv -join ' ')
    $note = ''
    if ($srv.Name -eq 'blender') { $note = '官方 Lab MCP 桥接（blender_mcp_bridge.py），默认端口 9876' }
    if ($srv.Name -eq 'blender-community') { $note = '社区版 MCP for Blender（ahujasid/mcp-for-blender），默认端口 9876，与 Lab MCP 共用端口需手动切换' }
    if ($srv.Name -like 'tuanjie*') { $note = 'Tuanjie / Unity MCP（stdio）' }
    if ($ports) { $note += ' · 配置中出现端口：' + ($ports -join ',') }
    $envKeys = @()
    if ($cfg.env) { $envKeys = @($cfg.env.PSObject.Properties.Name) }
    if ($envKeys.Count) { $note += ' · env 变量名：' + ($envKeys -join ',') }
    $mcp += NewItem ("$($srv.Name)") $desc.Trim() $mf $note 'configured'
  }
}
foreach ($srv in [regex]::Matches("$ct", '(?m)^\[mcp_servers\.([^\]\.]+)\]') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique) {
  $cmd = ''
  if ($ct -match "(?ms)^\[mcp_servers\.$([regex]::Escape($srv))\]\s*(.*?)(^\[|\z)") {
    $blk = $Matches[1] -split '\r?\n'
    $c1 = $blk | Where-Object { $_ -match '^\s*command\s*=\s*(.+)$' } | Select-Object -First 1
    if ($c1 -match '^\s*command\s*=\s*(.+)$') { $cmd = $Matches[1].Trim().Trim("'").Trim('"') }
    $a1 = $blk | Where-Object { $_ -match '^\s*args\s*=\s*(.+)$' } | Select-Object -First 1
    if ($a1 -match '^\s*args\s*=\s*(.+)$') { $cmd += ' ' + ($Matches[1] -replace '[\[\]"'']', '' -replace '\s*,\s*', ' ') }
  }
  $mcp += NewItem $srv $cmd.Trim() $codexCfg 'Codex 配置内的 MCP 服务' 'configured'
}

# ---------------- 汇总 ----------------
$categories = @(
  [pscustomobject][ordered]@{ id = 'hardware'; title = '硬件与系统'; items = @($hw) },
  [pscustomobject][ordered]@{ id = 'subscriptions'; title = '订阅与 AI / 模型配置（已脱敏）'; items = @($subs) },
  [pscustomobject][ordered]@{ id = 'cli'; title = 'CLI 工具与运行时'; items = @($cli) },
  [pscustomobject][ordered]@{ id = 'software'; title = '创作与开发软件'; items = @($soft) },
  [pscustomobject][ordered]@{ id = 'mcp'; title = 'MCP 服务'; items = @($mcp) }
)

# ---------------- 差异对比与历史 ----------------
function Flatten($doc) {
  $map = [ordered]@{}
  foreach ($c in $doc.categories) { foreach ($it in $c.items) { $k = "$($c.title) › $($it.name)"; if ($it.path) { $k += " [$($it.path)]" }; $map[$k] = "$($it.value)" } }
  $map
}
$now = NowSh
$stamp = $now.ToString("yyyy-MM-dd'T'HH:mm:ss+08:00")
$history = @()
$changes = @()
$prev = $null
if (Test-Path -LiteralPath $JsonPath) {
  try { $prev = (ReadText $JsonPath) | ConvertFrom-Json } catch { $prev = $null }
}
if ($prev) {
  if ($prev.history) { $history = @($prev.history) }
  $old = Flatten $prev
  $new = [ordered]@{}
  foreach ($c in $categories) { foreach ($it in $c.items) { $k2 = "$($c.title) › $($it.name)"; if ($it.path) { $k2 += " [$($it.path)]" }; $new[$k2] = "$($it.value)" } }
  foreach ($k in $new.Keys) {
    if (-not $old.Contains($k)) { $changes += "新增：$k = $($new[$k])" }
    elseif ($old[$k] -ne $new[$k]) { $changes += "变更：$k：$($old[$k]) → $($new[$k])" }
  }
  foreach ($k in $old.Keys) { if (-not $new.Contains($k)) { $changes += "移除：$k（原 $($old[$k])）" } }
  if ($changes.Count) {
    $history = @([pscustomobject][ordered]@{ at = $stamp; summary = "更新：检测到 $($changes.Count) 处变化"; changes = @($changes) }) + $history
  }
} else {
  $cnt = ($categories | ForEach-Object { $_.items.Count } | Measure-Object -Sum).Sum
  $history = @([pscustomobject][ordered]@{ at = $stamp; summary = "首次盘点：建立 Rayu-Working 开发环境清单（$cnt 项）"; changes = @(
    'Blender：' + (($blenderVers | ForEach-Object { $_.ver }) -join '、') + $(if ($has53) { '；已安装 5.3+' } else { '；尚未安装 5.3+' })
,
    '新建 dev-env.html 网页、DEV_ENV.md 与 data/dev-env.json，并接入日记'
  ) })
}

$doc = [pscustomobject][ordered]@{
  schema_version = 1
  title = 'Rayu-Working 开发环境清单'
  host = $env:COMPUTERNAME
  updated_at = $stamp
  timezone = 'Asia/Shanghai (UTC+8)'
  generator = 'tools/audit-rayu-working-env.ps1'
  redaction = '不含任何 API key / token / cookie / 密码 / webhook 密钥；仅记录服务名、方案、账号标识、Base URL、默认模型与配置状态'
  categories = $categories
  history = @($history)
}

$json = $doc | ConvertTo-Json -Depth 12
$json = [regex]::Replace($json, '\\u([0-9a-fA-F]{4})', { param($m) [string][char][Convert]::ToInt32($m.Groups[1].Value, 16) })

# ---------------- Markdown ----------------
function MdEsc($s) { "$s" -replace '\|', '\|' -replace '\r?\n', ' ' }
$md = New-Object System.Collections.Generic.List[string]
$md.Add('# Rayu-Working 开发环境清单')
$md.Add('')
$md.Add('（由 `tools/audit-rayu-working-env.ps1` 自动生成；' + '网页版：[dev-env.html](' + $SiteBase + 'dev-env.html)。所有密钥均已脱敏。）')
$md.Add('')
$md.Add("- 更新时间：$($now.ToString('yyyy-MM-dd HH:mm')) Asia/Shanghai")
$md.Add("- 主机：$($env:COMPUTERNAME)")
$md.Add('')
foreach ($c in $categories) {
  $md.Add("## $($c.title)")
  $md.Add('')
  $md.Add('| 项目 | 值 | 路径 | 备注 |')
  $md.Add('| --- | --- | --- | --- |')
  foreach ($it in $c.items) {
    $p = if ($it.path) { '`' + (MdEsc $it.path) + '`' } else { '' }
    $note = MdEsc $it.note
    if ($it.status -eq 'missing') { $note = ('⚠ ' + $note).Trim() }
    $md.Add("| $(MdEsc $it.name) | $(MdEsc $it.value) | $p | $note |")
  }
  $md.Add('')
}
$md.Add('## 更新日志')
$md.Add('')
foreach ($h in $history) {
  $md.Add("- **$($h.at.Substring(0,16) -replace 'T',' ')** · $($h.summary)")
  foreach ($ch in @($h.changes)) { if ($ch) { $md.Add("  - $(MdEsc $ch)") } }
}
$md.Add('')
$mdText = ($md -join "
")

# ---------------- 密钥扫描 ----------------
$secretPatterns = @(
  'sk-[A-Za-z0-9_\-]{16,}', 'ghp_[A-Za-z0-9]{20,}', 'gho_[A-Za-z0-9]{20,}', 'github_pat_[A-Za-z0-9_]{20,}',
  'AIza[0-9A-Za-z_\-]{30,}', 'xox[baprs]-[A-Za-z0-9\-]{10,}', 'AKIA[0-9A-Z]{16}', 'eyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\.',
  'tskey-[A-Za-z0-9\-]{10,}', '(?i)(api[_\-]?key|token|secret|password|passwd|cookie|webhook)["'']?\s*[:=]\s*["'']?[A-Za-z0-9_\-\.\/\+]{8,}'
)
function SecretScan($text, $label) {
  $hits = 0
  foreach ($p in $secretPatterns) { $m = [regex]::Matches($text, $p); if ($m.Count) { $hits += $m.Count; Write-Warning "$label 命中疑似密钥模式：$p（$($m.Count) 处）" } }
  $hits
}
$bad = (SecretScan $json 'dev-env.json') + (SecretScan $mdText 'DEV_ENV.md')
if ($bad -gt 0) { throw "密钥扫描未通过，已放弃写入。" }

if (-not (Test-Path -LiteralPath $DataDir)) { New-Item -ItemType Directory -Path $DataDir | Out-Null }
WriteText $JsonPath ($json + "
")
WriteText $MdPath $mdText
Write-Host "已写入 $JsonPath"
Write-Host "已写入 $MdPath"
Write-Host ("本次变化：{0} 处" -f $changes.Count)
$changes | ForEach-Object { Write-Host "  $_" }

# ---------------- 日记集成 ----------------
if ($DiaryDate) {
  if ($DiaryDate -eq 'today') { $DiaryDate = $now.ToString('yyyy-MM-dd') }
  if ($DiaryDate -notmatch '^\d{4}-\d{2}-\d{2}$') { throw "DiaryDate 需为 YYYY-MM-DD 或 today" }
  $diaryPath = Join-Path $RepoRoot "diary\$DiaryDate.md"
  $bv = ($blenderVers | ForEach-Object { ($_.ver -replace '^Blender\s+', '') }) -join ' / '
  $cliCount = @($cli | Where-Object { $_.status -ne 'missing' }).Count
  $softCount = @($soft).Count
  $mcpCount = @($mcp | Where-Object { $_.status -eq 'configured' }).Count
  $codexV = ($cli | Where-Object { $_.name -eq 'codex' }).value
  $sec = New-Object System.Collections.Generic.List[string]
  $sec.Add('## 开发环境清单')
  $sec.Add('')
  $sec.Add("- Rayu-Working 开发环境快照（$($now.ToString('yyyy-MM-dd HH:mm')) Asia/Shanghai）：[网页版 dev-env.html]($($SiteBase)dev-env.html) · [Markdown 版 DEV_ENV.md](https://github.com/keepline/rayu-daily/blob/main/DEV_ENV.md)")
  $sec.Add("- Blender 已装：$bv；**5.3+ " + $(if ($has53) { '已安装' } else { '尚未安装' }) + "**（长期规则：默认用 5.3 及以上）。")
  $sec.Add("- CLI / 运行时 $cliCount 项（$codexV 等）；创作与开发软件 $softCount 项；MCP 服务 $mcpCount 个。")
  if ($prev -and $changes.Count) { $sec.Add("- 与上次快照相比有 $($changes.Count) 处变化，详见网页「更新日志」。") }
  elseif ($prev) { $sec.Add('- 与上次快照相比无变化。') }
  else { $sec.Add('- 首次盘点，后续每次运行盘点脚本会自动对比并记录变化。') }
  $sec.Add('- 更新方法：`powershell -ExecutionPolicy Bypass -File D:\AI\rayu-daily\tools\audit-rayu-working-env.ps1 -DiaryDate today`')
  $sec.Add('')
  $block = ($sec -join "
")

  if (Test-Path -LiteralPath $diaryPath) {
    $dt = ReadText $diaryPath
  } else {
    $dt = "---
title: 开发环境清单 · Rayu-Working
weather: 
mood: 
---

"
    if (-not $NoDiaryProjects) {
      $pp = Join-Path $RepoRoot 'PROJECTS.md'
      if (Test-Path -LiteralPath $pp) {
        $pt = ReadText $pp
        $body = ($pt -replace '(?s)^#\s*项目清单\s*\r?\n', '') -replace '(?m)^（权威副本.*$', ''
        $dt += "## 项目清单

截至 $DiaryDate
" + $body.Trim() + "
"
      }
    }
  }
  $nl = if ($dt -match "\r\n") { "crlf" } else { "lf" }
  $dtN = $dt -replace "\r\n", "`n"
  if ($dtN -match '(?m)^## 开发环境清单\s*$') {
    $dtN = [regex]::Replace($dtN, '(?ms)^## 开发环境清单\s*\n.*?(?=^## |\z)', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block + "`n" })
  } elseif ($dtN -match '(?m)^## 项目清单\s*$') {
    $dtN = [regex]::Replace($dtN, '(?m)^## 项目清单\s*$', [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $block + "`n## 项目清单" }, 1)
  } else {
    $dtN = $dtN.TrimEnd() + "`n`n" + $block
  }
  if ($nl -eq "crlf") { $dtN = $dtN -replace "(?<!\r)\n", "`r`n" }
  if ((SecretScan $dtN 'diary') -gt 0) { throw "日记密钥扫描未通过" }
  WriteText $diaryPath $dtN
  Write-Host "已更新 $diaryPath"
  $py = CmdInfo 'python'
  if ($py) { Push-Location $RepoRoot; & $py build.py; Pop-Location }
}

if ($Commit -or $Push) {
  Push-Location $RepoRoot
  git add data/dev-env.json DEV_ENV.md dev-env.html tools/ index.html README.md 2>$null
  if ($DiaryDate) { git add "diary/$DiaryDate.md" manifest.json }
  $staged = git diff --cached --name-only
  if ($staged) {
    $dlabel = if ($DiaryDate) { $DiaryDate } else { $now.ToString('yyyy-MM-dd') }
    git commit -m "diary: $dlabel Rayu-Working 开发环境清单更新" | Out-Null
    Write-Host "已提交：$(git rev-parse --short HEAD)"
  } else { Write-Host '没有需要提交的变更' }
  if ($Push) { git push origin main 2>&1 | ForEach-Object { "$_" } }
  Pop-Location
}
