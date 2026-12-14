[CmdletBinding()]
param([switch] $CheckOnly)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw 'On macOS or Linux, run bash ./build.sh.'
}
$root = $PSScriptRoot
$envFile = Join-Path $root '.env'

function Invoke-Docker {
    & $script:DockerExe @args
    if ($LASTEXITCODE -ne 0) { throw "Docker command failed (exit code $LASTEXITCODE): docker $($args -join ' ')" }
}
function Find-Docker {
    $cmd = Get-Command docker.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($path in @(
        "$env:ProgramFiles\Docker\Docker\resources\bin\docker.exe",
        "$env:LOCALAPPDATA\Programs\DockerDesktop\resources\bin\docker.exe"
    )) {
        if (Test-Path -LiteralPath $path) { return $path }
    }
}
function Test-NativeSuccess {
    param([string] $File)
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    & $File @args 2>$null | Out-Null
    return $LASTEXITCODE -eq 0
}
function Test-Engine {
    Test-NativeSuccess $script:DockerExe info
}

$wsl = Get-Command wsl.exe -ErrorAction SilentlyContinue
$wslReady = $false
if ($wsl) {
    $wslReady = (Test-NativeSuccess $wsl.Source --version) -and (Test-NativeSuccess $wsl.Source --status)
}
if (-not $wslReady) {
    if ($CheckOnly) { throw 'WSL 2 is missing, outdated, or inaccessible.' }
    if (-not $wsl) { throw 'wsl.exe is missing. Enable WSL on a supported Windows version, then rerun.' }
    $identity = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Open PowerShell as Administrator and rerun to install WSL 2.'
    }
    & $wsl.Source --install --no-distribution
    if ($LASTEXITCODE -notin 0,3010) { throw "WSL installation failed (exit code $LASTEXITCODE)." }
    Write-Host 'Complete any Windows restart requested by WSL, then rerun build.ps1.'
    exit 3010
}

$script:DockerExe = Find-Docker
if (-not $script:DockerExe) {
    if ($CheckOnly) { throw 'Docker Desktop is missing.' }
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) { throw 'Windows Package Manager is unavailable. Install Docker Desktop from https://docs.docker.com/desktop/setup/install/windows-install/ and rerun.' }
    & $winget.Source install --id Docker.DockerDesktop --exact --source winget
    if ($LASTEXITCODE -ne 0) { throw "Docker Desktop installation failed (exit code $LASTEXITCODE)." }
    $script:DockerExe = Find-Docker
    if (-not $script:DockerExe) { throw 'Open a new PowerShell window and rerun build.ps1 to load the Docker CLI.' }
}
Invoke-Docker compose version
$endpoint = $env:DOCKER_HOST
if (-not $endpoint) { $endpoint = (Invoke-Docker context inspect --format '{{.Endpoints.docker.Host}}').Trim() }
if ($endpoint -notlike 'npipe://*') { throw 'Select a local Docker Desktop context before running the build.' }

if (-not (Test-Engine)) {
    if ($CheckOnly) { throw 'Docker Desktop is stopped or inaccessible.' }
    $desktop = @(
        "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe",
        "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe"
    ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $desktop) { throw 'Start Docker Desktop and rerun build.ps1.' }
    Start-Process -FilePath $desktop -WindowStyle Hidden
    Write-Host 'Waiting for Docker Desktop. Complete any first-run prompts.'
    for ($attempt = 0; $attempt -lt 60; $attempt++) {
        if (Test-Engine) { break }
        Start-Sleep -Seconds 2
    }
    if (-not (Test-Engine)) { throw 'The Docker engine did not become available.' }
}
if ((Invoke-Docker info --format '{{.OSType}}').Trim() -ne 'linux') {
    throw 'Switch Docker Desktop to Linux containers and rerun build.ps1.'
}
if ($CheckOnly) {
    Write-Host 'WSL 2, Docker, and Compose are ready.'
    exit 0
}

if (-not (Test-Path -LiteralPath $envFile)) {
    $volumes = @(Invoke-Docker volume ls --quiet)
    if ($volumes -contains 'demo-databases-postgres_pg-data') {
        throw 'The PostgreSQL data volume already exists. Restore its original .env file before continuing.'
    }
    $random = [byte[]]::new(24)
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($random) } finally { $rng.Dispose() }
    $password = 'Db7_' + [BitConverter]::ToString($random).Replace('-', '').ToLowerInvariant()
    $stream = [IO.File]::Open($envFile, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
    try {
        $contents = [Text.Encoding]::ASCII.GetBytes("DEMO_SQL_PASSWORD=$password" + [Environment]::NewLine)
        $stream.Write($contents, 0, $contents.Length)
    } finally { $stream.Dispose() }
    Remove-Variable password,random,contents
}

$savedEnvironment = [IO.File]::ReadAllText($envFile)
if ($savedEnvironment -notmatch '(?m)^QUIZ_DB_PASSWORD=.+') {
    $random = [byte[]]::new(24)
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($random) } finally { $rng.Dispose() }
    $quizPassword = 'Quiz7_' + [BitConverter]::ToString($random).Replace('-', '').ToLowerInvariant()
    [IO.File]::AppendAllText($envFile, [Environment]::NewLine + 'QUIZ_DB_PASSWORD=' + $quizPassword + [Environment]::NewLine, [Text.Encoding]::ASCII)
    Remove-Variable quizPassword,random
}
Remove-Variable savedEnvironment

$compose = @('compose','--env-file',$envFile,'-f',(Join-Path $root 'compose.yaml'))
Invoke-Docker @compose config --quiet
Invoke-Docker @compose --profile setup pull postgres load-datasets dbgate
Invoke-Docker @compose build lab slides
Invoke-Docker @compose up -d --wait --wait-timeout 300 postgres
Invoke-Docker @compose run --rm --name demo-databases-postgres-loader load-datasets
Invoke-Docker @compose up -d --wait --wait-timeout 150 dbgate lab
Invoke-Docker @compose ps
Write-Host "Open the SQL Lab at http://$(Invoke-Docker @compose port lab 8080)"
