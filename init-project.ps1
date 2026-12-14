[CmdletBinding()]
param(
    [string]$Name,
    [string]$Output,
    [string[]]$OldTokens = @('AppSkeleton'),
    [switch]$Strict,                 # chỉ dùng khi chuẩn hoá từ tên phổ biến như Source

    [int]$ServerHttpsPort,
    [int]$ServerHttpPort,
    [int]$ClientPort,

    [string]$JwtKey,
    [string]$JwtIssuer,
    [string]$JwtAudience,

    [string]$DbServer,
    [string]$DbName,
    [string]$DbUser,
    [string]$DbPassword,
    [switch]$WindowsAuth,

    [switch]$NoPrompt
)

$ErrorActionPreference = 'Stop'

$SentinelClientPort = '59001'
$SentinelHttpsPort  = '59002'
$SentinelHttpPort   = '59003'
$skipDirs = 'bin','obj','node_modules','.git','.vs','.angular','dist','.idea'
$textExt  = '.cs','.csproj','.esproj','.sln','.slnx','.json','.ts','.js','.mjs','.html',
            '.scss','.css','.md','.sql','.config','.xml','.props','.targets','.yml',
            '.yaml','.http','.cshtml','.razor','.txt'

function Ask([string]$label, [string]$default = '') {
    if ($NoPrompt) { return $default }
    $suffix = if ($default) { " [$default]" } else { '' }
    $v = Read-Host "$label$suffix"
    if ([string]::IsNullOrWhiteSpace($v)) { $default } else { $v.Trim() }
}
function Ask-Secret([string]$label) {
    if ($NoPrompt) { return '' }
    $sec = Read-Host $label -AsSecureString
    [Net.NetworkCredential]::new('', $sec).Password
}
function Quote-CsValue([string]$v) {
    if ($v -match '[;"''\s=]') { '"' + $v.Replace('"', '""') + '"' } else { $v }
}
function Json-Escape([string]$s) {
    $j = $s | ConvertTo-Json -Compress
    $j.Substring(1, $j.Length - 2)
}

# ---------- 1. Thu thập thông tin ----------
if (-not $Name) { $Name = Ask 'Tên project (chữ và số, không dấu, không khoảng trắng)' }
if ($Name -notmatch '^[A-Za-z][A-Za-z0-9]*$') { throw "Tên '$Name' không hợp lệ." }
if (-not $Output) { $Output = Join-Path (Split-Path $PSScriptRoot -Parent) $Name }
if (Test-Path $Output) { throw "Folder '$Output' đã tồn tại." }

if (-not $ServerHttpsPort) { $ServerHttpsPort = Get-Random -Minimum 7000 -Maximum 8000 }
if (-not $ServerHttpPort)  { $ServerHttpPort  = Get-Random -Minimum 5000 -Maximum 6000 }
if (-not $ClientPort)      { $ClientPort      = Get-Random -Minimum 4300 -Maximum 5000 }

if (-not $JwtIssuer)   { $JwtIssuer   = Ask 'JWT Issuer'   $Name }
if (-not $JwtAudience) { $JwtAudience = Ask 'JWT Audience' "${Name}Client" }
if (-not $JwtKey)      { $JwtKey      = Ask 'JWT Key (Enter = tự sinh ngẫu nhiên)' }
if (-not $JwtKey) {
    $bytes = New-Object byte[] 48
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $JwtKey = [Convert]::ToBase64String($bytes)
}

if (-not $DbServer) { $DbServer = Ask 'SQL Server (tên/địa chỉ server)' 'localhost' }
if (-not $DbName)   { $DbName   = Ask 'Tên database' $Name }
if (-not $WindowsAuth -and -not $DbUser) {
    $DbUser = Ask 'SQL username (Enter = dùng Windows Authentication)'
    if ($DbUser) { if (-not $DbPassword) { $DbPassword = Ask-Secret 'SQL password' } }
    else { $WindowsAuth = $true }
}

$cs = "Server=$(Quote-CsValue $DbServer);Database=$(Quote-CsValue $DbName);"
if ($WindowsAuth) { $cs += 'Integrated Security=True;' }
else { $cs += "User Id=$(Quote-CsValue $DbUser);Password=$(Quote-CsValue $DbPassword);" }
$cs += 'TrustServerCertificate=True;'

$plain = @{
    '__JWT_KEY__' = $JwtKey; '__JWT_ISSUER__' = $JwtIssuer; '__JWT_AUDIENCE__' = $JwtAudience
    '__CONNECTION_STRING__' = $cs; '__DB_NAME__' = $DbName
}
$json = @{}
$plain.GetEnumerator() | ForEach-Object { $json[$_.Key] = Json-Escape $_.Value }

$ports = @{
    $SentinelClientPort = "$ClientPort"
    $SentinelHttpsPort  = "$ServerHttpsPort"
    $SentinelHttpPort   = "$ServerHttpPort"
}

# ---------- 2. Copy source khung ----------
robocopy $PSScriptRoot $Output /E /XD $skipDirs /XF init-project.ps1 /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Copy thất bại (robocopy $LASTEXITCODE)" }

# ---------- 3. Bảng đổi tên (giữ kiểu hoa/thường) ----------
$map = [System.Collections.Generic.Dictionary[string,string]]::new([StringComparer]::Ordinal)
foreach ($t in $OldTokens) {
    $map[$t.ToLower()] = $Name.ToLower()
    $map[$t.ToUpper()] = $Name
    $map[$t]           = $Name
}
$pattern = '(' + (($map.Keys | Sort-Object Length -Descending | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')'
if ($Strict) {
    $pattern = '(?<![A-Za-z0-9])' + $pattern + '(?=_DAL|_Services|\.Server|\.client|\.slnx|\.esproj|\.csproj)'
}
$regex     = [regex]::new($pattern)
$evaluator = [Text.RegularExpressions.MatchEvaluator]{ param($m) $map[$m.Value] }
function Convert-Text([string]$s) { $regex.Replace($s, $evaluator) }

function Read-TextFile([string]$path) {
    $b = [IO.File]::ReadAllBytes($path)
    if ($b.Length -ge 2 -and $b[0] -eq 0xFF -and $b[1] -eq 0xFE) {
        return @{ Text = [Text.Encoding]::Unicode.GetString($b, 2, $b.Length - 2); Enc = [Text.UnicodeEncoding]::new($false, $true) }
    }
    if ($b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF) {
        return @{ Text = [Text.Encoding]::UTF8.GetString($b, 3, $b.Length - 3); Enc = [Text.UTF8Encoding]::new($true) }
    }
    @{ Text = [Text.Encoding]::UTF8.GetString($b); Enc = [Text.UTF8Encoding]::new($false) }
}

# ---------- 4. Thay nội dung file ----------
Get-ChildItem $Output -Recurse -File -Force |
    Where-Object { $textExt -contains $_.Extension.ToLower() } |
    ForEach-Object {
        $r = Read-TextFile $_.FullName
        $text = $r.Text

        if ($_.Name -eq 'package-lock.json') {
            $new = [regex]::Replace($text, '("name"\s*:\s*")([^"]*)(")',
                { param($m) $m.Groups[1].Value + (Convert-Text $m.Groups[2].Value) + $m.Groups[3].Value })
        }
        else {
            $new = Convert-Text $text
            $table = if ($_.Extension -ieq '.json') { $json } else { $plain }
            foreach ($k in $table.Keys) { $new = $new.Replace($k, $table[$k]) }
            foreach ($p in $ports.Keys) { $new = [regex]::Replace($new, "(?<!\d)$p(?!\d)", $ports[$p]) }
        }

        if ($new -ne $text) { [IO.File]::WriteAllText($_.FullName, $new, $r.Enc) }
    }

# ---------- 5. Đổi tên file + folder (con trước, cha sau) ----------
Get-ChildItem $Output -Recurse -Force |
    Sort-Object { $_.FullName.Length } -Descending |
    ForEach-Object {
        $n = Convert-Text $_.Name
        if ($n -ne $_.Name) { Rename-Item -LiteralPath $_.FullName -NewName $n }
    }

# ---------- 6. Kiểm tra sót ----------
$leftPattern = ($OldTokens | ForEach-Object { [regex]::Escape($_) }) -join '|'
$leftovers = Get-ChildItem $Output -Recurse -File -Force |
    Where-Object { $textExt -contains $_.Extension.ToLower() -and $_.Name -ne 'package-lock.json' } |
    Select-String -Pattern ($pattern + '|__JWT_KEY__|__JWT_ISSUER__|__JWT_AUDIENCE__|__CONNECTION_STRING__|__DB_NAME__') -CaseSensitive -List
$leftNames = Get-ChildItem $Output -Recurse -Force | Where-Object { $regex.IsMatch($_.Name) }

if ($leftovers -or $leftNames) {
    Write-Host "`nCòn sót tên gốc / placeholder ở:" -ForegroundColor Yellow
    $leftovers | ForEach-Object { Write-Host "  [nội dung] $($_.Path)" -ForegroundColor Yellow }
    $leftNames | ForEach-Object { Write-Host "  [tên]      $($_.FullName)" -ForegroundColor Yellow }
}

# ---------- 7. Tóm tắt ----------
Write-Host "`nĐã tạo project '$Name' tại: $Output" -ForegroundColor Green
Write-Host "  Server HTTPS : https://localhost:$ServerHttpsPort"
Write-Host "  Server HTTP  : http://localhost:$ServerHttpPort"
Write-Host "  Client (ng)  : https://localhost:$ClientPort"
Write-Host "  Database     : $DbName @ $DbServer"
Write-Host "`nBước tiếp theo:"
Write-Host "  1. Chạy database.sql trên SQL Server"
Write-Host "  2. cd `"$Output\$($Name.ToLower()).client`" ; npm install"
Write-Host "  3. Mở $Name.slnx bằng Visual Studio và chạy"