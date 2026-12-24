$sourceSkills = ".artifacts/gravitas/skills"
$sourcePlugins = ".artifacts/gravitas/plugins"
$targetDir = "C:/Users/Admin/.android-studio/skills"

if (!(Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force
}

if (Test-Path $sourceSkills) {
    Get-ChildItem -Path $sourceSkills -Directory | ForEach-Object {
        $dest = Join-Path $targetDir $_.Name
        if (Test-Path $dest) {
            Remove-Item -Recurse -Force $dest
        }
        Copy-Item -Recurse -Force $_.FullName $dest
        Write-Host "Installed skill: $($_.Name)"
    }
}

if (Test-Path $sourcePlugins) {
    Get-ChildItem -Path $sourcePlugins -Directory | ForEach-Object {
        if ($_.Name -eq "README.md") { continue }
        $dest = Join-Path $targetDir $_.Name
        if (Test-Path $dest) {
            Remove-Item -Recurse -Force $dest
        }
        Copy-Item -Recurse -Force $_.FullName $dest
        Write-Host "Installed plugin skill: $($_.Name)"
    }
}

Write-Host "Done installing skills!"
