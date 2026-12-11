$ErrorActionPreference = "Stop"
Set-Location "Z:\_project\MyWeb\hxnmi.github.io"

$backup = "Z:\_project\MyWeb\hxnmi-originals-backup"
New-Item -ItemType Directory -Force -Path $backup | Out-Null
New-Item -ItemType Directory -Force -Path "assets\posters" | Out-Null
$tmp = "assets\.tmp"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

Get-ChildItem assets -Filter *.mp4 | ForEach-Object {
    $src = $_.FullName
    $out = Join-Path $tmp $_.Name
    # fit in 800x800 box, keep aspect ratio, even dims; no audio (all videos are muted); faststart for streaming
    ffmpeg -hide_banner -loglevel error -y -i $src `
        -vf "scale=800:800:force_original_aspect_ratio=decrease:force_divisible_by=2" `
        -c:v libx264 -crf 28 -preset medium -an -pix_fmt yuv420p -movflags +faststart $out
    if ($LASTEXITCODE -ne 0) { throw "encode failed: $($_.Name)" }
    # poster: first frame as a small JPEG
    ffmpeg -hide_banner -loglevel error -y -i $src -frames:v 1 -q:v 4 `
        -vf "scale=800:800:force_original_aspect_ratio=decrease" `
        (Join-Path "assets\posters" ($_.BaseName + ".jpg"))
    # keep original outside the web root
    Copy-Item $src (Join-Path $backup $_.Name) -Force
    Move-Item $out $_.FullName -Force
    Write-Host "done: $($_.Name)"
}
Write-Host "ALL DONE"
