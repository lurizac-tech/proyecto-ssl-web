param(
    [string]$Password = "ssl-local-dev"
)

$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
$certificateDirectory = Join-Path $projectRoot "certs"
$configurationFile = Join-Path $PSScriptRoot "localhost.cnf"
$certificateFile = Join-Path $certificateDirectory "localhost.crt"
$privateKeyFile = Join-Path $certificateDirectory "localhost.key"
$pfxFile = Join-Path $certificateDirectory "localhost.pfx"

if (-not (Get-Command openssl -ErrorAction SilentlyContinue)) {
    throw "OpenSSL no está instalado o no está disponible en PATH. Instálalo y vuelve a ejecutar este script."
}

New-Item -ItemType Directory -Path $certificateDirectory -Force | Out-Null
Remove-Item $certificateFile, $privateKeyFile, $pfxFile -Force -ErrorAction SilentlyContinue

openssl req -x509 -newkey rsa:2048 -sha256 -days 365 -nodes `
    -keyout $privateKeyFile -out $certificateFile -config $configurationFile

openssl pkcs12 -export -out $pfxFile -inkey $privateKeyFile -in $certificateFile `
    -passout "pass:$Password" -name "localhost development certificate"

Remove-Item $privateKeyFile -Force
Write-Host "Certificado creado en $pfxFile"
Write-Host "Contraseña del certificado: $Password"