# Paths — update these to match your machine
$DriveFolder = "H:\My Drive\HarelRecipes"
$RepoFolder  = "F:\Work\Recipes"

if (-not (Test-Path $DriveFolder)) {
    Write-Error "Drive folder not found: $DriveFolder"
    exit 1
}
if (-not (Test-Path $RepoFolder)) {
    Write-Error "Repo folder not found: $RepoFolder"
    exit 1
}

$htmlFiles = Get-ChildItem -Path $DriveFolder -Filter "*.html" -File
if ($htmlFiles.Count -eq 0) {
    Write-Host "No HTML files found in Drive folder."
    exit 0
}

foreach ($file in $htmlFiles) {
    Copy-Item -Path $file.FullName -Destination (Join-Path $RepoFolder $file.Name) -Force
}

Push-Location $RepoFolder
try {
    git add *.html
    $changes = git status --porcelain

    if (-not $changes) {
        Write-Host "No new changes to sync."
        exit 0
    }

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm"
    git commit -m "Sync recipes from Drive ($timestamp)"
    git push origin main

    Write-Host "Sync complete. Files pushed to GitHub!" -ForegroundColor Green
}
finally {
    Pop-Location
}