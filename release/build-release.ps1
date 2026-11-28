param(
    [ValidateSet('apk', 'appbundle')]
    [string]$Format = 'apk'
)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $publisher = Get-Content -LiteralPath 'assets/publisher.json' -Raw | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace($publisher.name) -or
        [string]::IsNullOrWhiteSpace($publisher.supportEmail) -or
        [string]::IsNullOrWhiteSpace($publisher.effectiveDate) -or
        [string]::IsNullOrWhiteSpace($publisher.supportRetention)) {
        throw 'Fill in the publisher details and confirmed support retention policy in assets/publisher.json.'
    }
    if ($publisher.supportEmail -notmatch '^[^\s@]+@[^\s@]+\.[^\s@]+$') {
        throw 'Enter a valid support email in assets/publisher.json.'
    }
    if (-not (Test-Path -LiteralPath 'android/key.properties' -PathType Leaf)) {
        throw 'Set up android/key.properties using the publisher release key. See release/README.md.'
    }

    flutter build $Format --release
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter release build failed with exit code $LASTEXITCODE."
    }
} finally {
    Pop-Location
}
