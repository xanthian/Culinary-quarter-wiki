# Copies the pages in the wiki folder to this repository's GitHub wiki.
# The wiki needs one saved page before this works: open the Wiki tab and press "Create the first page".
param([string]$WikiUrl = 'https://github.com/xanthian/Culinary-corner-wiki.wiki.git')

$pages = Join-Path $PSScriptRoot 'wiki'
$work = Join-Path ([IO.Path]::GetTempPath()) ('wiki-' + [guid]::NewGuid().ToString('N'))

git clone $WikiUrl $work
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Could not open the wiki. Create its first page on GitHub, then run this again.' -ForegroundColor Red
    exit 1
}

Copy-Item -Path (Join-Path $pages '*') -Destination $work -Recurse -Force
git -C $work add -A
git -C $work diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
    Write-Host 'The wiki is already up to date.' -ForegroundColor Green
} else {
    git -C $work commit --quiet -m 'Update the player guide'
    if ($LASTEXITCODE -eq 0) { git -C $work push origin HEAD }
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'The wiki was not updated. The message above says why.' -ForegroundColor Red
        exit 1
    }
    Write-Host 'The wiki is published.' -ForegroundColor Green
}
Remove-Item -Path $work -Recurse -Force
