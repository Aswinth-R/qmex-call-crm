param (
    [string]$Password = $env:PGPASSWORD,
    [string]$HostName = $env:PGHOST,
    [string]$Database = $env:PGDATABASE,
    [string]$User = $env:PGUSER
)

if (-not $Password -or -not $HostName -or -not $Database -or -not $User) {
    Write-Host "[!] Provide -Password, -HostName, -Database, -User or set PGPASSWORD, PGHOST, PGDATABASE, PGUSER env vars." -ForegroundColor Red
    exit 1
}

$PsqlPath = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
if (-not (Test-Path $PsqlPath)) {
    Write-Host "[!] psql.exe not found at standard path $PsqlPath" -ForegroundColor Red
    exit 1
}

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host " Testing Neon PostgreSQL Connection" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "Host:     $HostName"
Write-Host "Database: $Database"
Write-Host "User:     $User"
Write-Host "Testing credentials..." -ForegroundColor Yellow

$ConnString = "postgresql://${User}:${Password}@${HostName}/${Database}?sslmode=require"

$env:PGPASSWORD = $Password
$output = & $PsqlPath $ConnString -c "SELECT current_database() AS db, current_user AS usr, version();" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n[SUCCESS] Successfully connected to Neon PostgreSQL database '$Database'!" -ForegroundColor Green
    Write-Host $output
} else {
    Write-Host "`n[ERROR] Connection failed!" -ForegroundColor Red
    Write-Host $output -ForegroundColor Red
    Write-Host "`nNote: In Neon Console, click 'Reset password' next to role '$User' or click the 'Show password' eye icon to verify your exact active password." -ForegroundColor Yellow
}
