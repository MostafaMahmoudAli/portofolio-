# Links the real poster images into the prototype.
#
# The prototype reuses the main app's screenshots and videos instead of copying
# them. A directory junction keeps one copy on disk and makes the prototype
# work on a fresh clone.
#
# Run from the repository root:
#   powershell -ExecutionPolicy Bypass -File prototype_featured/tool/setup_media.ps1
#
# The junction is machine-local, so it is not committed (see .gitignore).

$ErrorActionPreference = 'Stop'

$repo = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$target = Join-Path $repo 'web\media'
$link = Join-Path $repo 'prototype_featured\web\media'

if (-not (Test-Path -LiteralPath $target)) {
    throw "Source media folder not found: $target"
}

if (Test-Path -LiteralPath $link) {
    Write-Output "Already linked: $link"
    exit 0
}

New-Item -ItemType Junction -Path $link -Target $target | Out-Null
Write-Output "Linked $link -> $target"
