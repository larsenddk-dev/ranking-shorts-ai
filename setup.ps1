# Windows setup: installs Python, ffmpeg, yt-dlp and Pillow, then checks each one.
# Run in PowerShell from this folder:  powershell -ExecutionPolicy Bypass -File setup.ps1
$ErrorActionPreference = "Continue"

function Have($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

if (-not (Have "winget")) {
  Write-Host "winget not found. Install 'App Installer' from the Microsoft Store, then run this again." -ForegroundColor Red
  exit 1
}

if (-not (Have "python")) { winget install -e --id Python.Python.3.11 --accept-package-agreements --accept-source-agreements }
if (-not (Have "ffmpeg")) { winget install -e --id Gyan.FFmpeg --accept-package-agreements --accept-source-agreements }
if (-not (Have "yt-dlp")) { winget install -e --id yt-dlp.yt-dlp --accept-package-agreements --accept-source-agreements }

# PATH changes from winget only reach NEW terminals; refresh this one.
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")

if (Have "python") { python -m pip install --upgrade pip pillow }

Write-Host "`n--- check ---"
$ok = $true
foreach ($t in @(@("python","--version"), @("ffmpeg","-version"), @("yt-dlp","--version"))) {
  if (Have $t[0]) { Write-Host ("OK   " + $t[0]) -ForegroundColor Green }
  else { Write-Host ("FAIL " + $t[0] + "  (open a NEW terminal and run this script again)") -ForegroundColor Red; $ok = $false }
}
if (Have "python") {
  python -c "import PIL" 2>$null
  if ($LASTEXITCODE -eq 0) { Write-Host "OK   Pillow" -ForegroundColor Green } else { Write-Host "FAIL Pillow" -ForegroundColor Red; $ok = $false }
}
if ($ok) { Write-Host "`nAll set. Open this folder in Claude Code and say: make me a ranking video." -ForegroundColor Green }
Write-Host "Optional: a voice tool such as ElevenLabs. Not needed to run the workflow."
