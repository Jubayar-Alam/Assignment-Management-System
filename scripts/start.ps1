[CmdletBinding()]
param(
    [switch]$NoBuild
)

$ErrorActionPreference = "Stop"
$repositoryRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $repositoryRoot

function New-RandomSecret {
    param([int]$ByteCount = 32)

    $bytes = [byte[]]::new($ByteCount)
    $generator = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $generator.GetBytes($bytes)
    }
    finally {
        $generator.Dispose()
    }

    return [Convert]::ToBase64String($bytes).TrimEnd([char[]]@("=")).Replace("+", "-").Replace("/", "_")
}

function Get-EnvValue {
    param(
        [string]$Text,
        [string]$Name
    )

    $pattern = "(?m)^" + [regex]::Escape($Name) + "=(.*)$"
    $match = [regex]::Match($Text, $pattern)
    if (-not $match.Success) {
        throw "The .env file is missing the required setting '$Name'. Compare it with .env.example."
    }

    return $match.Groups[1].Value.Trim().Trim('"')
}

function Set-EnvValue {
    param(
        [string]$Text,
        [string]$Name,
        [string]$Value
    )

    $pattern = "(?m)^" + [regex]::Escape($Name) + "=.*$"
    if (-not [regex]::IsMatch($Text, $pattern)) {
        throw "The .env template is missing the required setting '$Name'."
    }

    return [regex]::Replace($Text, $pattern, ($Name + '="' + $Value + '"'))
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw "Docker was not found. Install Docker Desktop, start it, and run this script again."
}

& docker compose version | Out-Host
if ($LASTEXITCODE -ne 0) {
    throw "Docker Compose v2 is required. Update Docker Desktop and try again."
}

$envPath = Join-Path $repositoryRoot ".env"
if (-not (Test-Path -LiteralPath $envPath)) {
    Copy-Item -LiteralPath (Join-Path $repositoryRoot ".env.example") -Destination $envPath
}

$envText = Get-Content -LiteralPath $envPath -Raw
$defaults = [ordered]@{
    POSTGRES_PASSWORD = "LocalOnlyChangeThisPostgresPassword"
    Jwt__Key = "ReplaceWithAtLeast32BytesOfCryptographicallyRandomData"
    SeedData__AdminPassword = "LocalOnlyAdmin!ChangeMe2026"
    SeedData__TeacherPassword = "LocalOnlyTeacher!ChangeMe2026"
    SeedData__StudentPassword = "LocalOnlyStudent!ChangeMe2026"
}
$generatedValues = @{}

foreach ($name in $defaults.Keys) {
    $currentValue = Get-EnvValue -Text $envText -Name $name
    if ($currentValue -eq $defaults[$name]) {
        $newValue = New-RandomSecret
        $envText = Set-EnvValue -Text $envText -Name $name -Value $newValue
        $generatedValues[$name] = $newValue
    }
}

if ($generatedValues.Count -gt 0) {
    $utf8WithoutBom = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($envPath, $envText, $utf8WithoutBom)
    Write-Host "Created or secured .env with fresh random local secrets." -ForegroundColor Green
}

$dockerArgs = @("compose", "up", "--build", "--detach", "--wait", "--wait-timeout", "180")
if ($NoBuild) {
    $dockerArgs = @("compose", "up", "--detach", "--wait", "--wait-timeout", "180")
}

Write-Host "Building and starting the Assignment Management System..." -ForegroundColor Cyan
& docker @dockerArgs
if ($LASTEXITCODE -ne 0) {
    Write-Warning "Startup failed. Recent container logs follow:"
    & docker compose logs --tail 100
    throw "The application did not start successfully. Check the logs above and the Docker Desktop status."
}

& docker compose ps
Write-Host ""
Write-Host "The application is running:" -ForegroundColor Green
Write-Host "  Frontend:  http://localhost:8080"
Write-Host "  Swagger:   http://localhost:8080/swagger"
Write-Host "  Readiness: http://localhost:8080/health/ready"
Write-Host ""

if ($generatedValues.Count -gt 0) {
    Write-Host "Local demo accounts (save these passwords):" -ForegroundColor Yellow
    Write-Host ("  Admin:   admin@school.com   / {0}" -f (Get-EnvValue -Text $envText -Name "SeedData__AdminPassword"))
    Write-Host ("  Teacher: teacher@school.com / {0}" -f (Get-EnvValue -Text $envText -Name "SeedData__TeacherPassword"))
    Write-Host ("  Student: student@school.com / {0}" -f (Get-EnvValue -Text $envText -Name "SeedData__StudentPassword"))
    Write-Host ""
}
else {
    Write-Host "Your existing .env was preserved. Existing demo credentials are stored in .env." -ForegroundColor Yellow
}

Write-Host "Stop the application with: docker compose down"
Write-Host "To permanently reset this local demo database: docker compose down --volumes"
