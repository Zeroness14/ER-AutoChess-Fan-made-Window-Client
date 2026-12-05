$ErrorActionPreference = 'Stop'
$cer = Join-Path $PSScriptRoot 'ERAutoChessFanMade-GitHubActions.cer'
if (-not (Test-Path $cer)) { throw 'Certificate file not found.' }
$cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($cer)
Write-Host "Certificate: $($cert.Subject)"
Write-Host "Thumbprint: $($cert.Thumbprint)"
$answer = Read-Host 'Install this certificate for the current Windows user? Type TRUST'
if ($answer -cne 'TRUST') { Write-Host 'Cancelled'; exit 1 }
Import-Certificate -FilePath $cer -CertStoreLocation 'Cert:\CurrentUser\Root' | Out-Null
Import-Certificate -FilePath $cer -CertStoreLocation 'Cert:\CurrentUser\TrustedPublisher' | Out-Null
Write-Host 'Certificate installed.'
