# =========================
# PianoMixer One-Click Setup for Windows
# =========================

Write-Host "Starting PianoMixer setup..." -ForegroundColor Cyan
$ErrorActionPreference = "Stop"

# --- Config ---
$PythonUrl = "https://www.python.org/ftp/python/3.11.5/python-3.11.5-embed-amd64.zip"
$FFmpegUrl = "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
$Workspace = "$PSScriptRoot\PianoMixer"
$PythonDir = "$Workspace\python"
$FFmpegDir = "$Workspace\ffmpeg"
$OutputDir = "$Workspace\output"
$ScriptName = "pianomixer.py"
$ReqFile = "$Workspace\requirements.txt"

# Create workspace folders
Write-Host "Preparing workspace..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $Workspace -Force | Out-Null
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

# --- Download and install Python ---
if (!(Test-Path "$PythonDir\python.exe")) {
    Write-Host "Downloading Python embeddable..." -ForegroundColor Yellow
    $pyZip = "$env:TEMP\python_embed.zip"
    Invoke-WebRequest $PythonUrl -OutFile $pyZip
    Expand-Archive $pyZip -DestinationPath $PythonDir -Force
    Remove-Item $pyZip
    # Enable pip
    (Get-Content "$PythonDir\python._pth") | ForEach-Object {
        $_ -replace '^#?import site', 'import site'
    } | Set-Content "$PythonDir\python._pth"
    & "$PythonDir\python.exe" -m ensurepip
}

# --- Download and install FFmpeg ---
if (!(Test-Path "$FFmpegDir\bin\ffmpeg.exe")) {
    Write-Host "Downloading FFmpeg..." -ForegroundColor Yellow
    $ffZip = "$env:TEMP\ffmpeg.zip"
    Invoke-WebRequest $FFmpegUrl -OutFile $ffZip
    Expand-Archive $ffZip -DestinationPath $Workspace -Force
    $ffFolder = Get-ChildItem $Workspace | Where-Object { $_.PSIsContainer -and $_.Name -like "ffmpeg*" }
    Rename-Item -Path $ffFolder.FullName -NewName "ffmpeg" -Force
    Remove-Item $ffZip
}

# --- Create requirements.txt ---
@"
pydub
yt-dlp
"@ | Set-Content $ReqFile -Encoding UTF8

# --- Create main Python script ---
@"
import os
from pydub import AudioSegment
import yt_dlp

# YouTube links placeholders
links = [
    'YOUTUBE_LINK_1',
    'YOUTUBE_LINK_2',
    'YOUTUBE_LINK_3',
    'YOUTUBE_LINK_4',
    'YOUTUBE_LINK_5',
    'YOUTUBE_LINK_6',
    'YOUTUBE_LINK_7',
    'YOUTUBE_LINK_8',
    'YOUTUBE_LINK_9',
    'YOUTUBE_LINK_10',
    'YOUTUBE_LINK_11',
    'YOUTUBE_LINK_12',
    'YOUTUBE_LINK_13',
    'YOUTUBE_LINK_14',
    'YOUTUBE_LINK_15',
    'YOUTUBE_LINK_16',
    'YOUTUBE_LINK_17',
    'YOUTUBE_LINK_18',
    'YOUTUBE_LINK_19',
    'YOUTUBE_LINK_20',
]

output_dir = os.path.join(os.path.dirname(__file__), "output")
os.makedirs(output_dir, exist_ok=True)

for link in links:
    if link.startswith("YOUTUBE_LINK_"):
        continue
    ydl_opts = {
        'format': 'bestaudio/best',
        'outtmpl': os.path.join(output_dir, '%(title)s.%(ext)s')
    }
    with yt_dlp.YoutubeDL(ydl_opts) as ydl:
        ydl.download([link])

print("Download complete. Files saved in:", output_dir)
"@ | Set-Content "$Workspace\$ScriptName" -Encoding UTF8

# --- Install dependencies ---
Write-Host "Installing Python dependencies..." -ForegroundColor Yellow
& "$PythonDir\python.exe" -m pip install --upgrade pip
& "$PythonDir\python.exe" -m pip install -r $ReqFile

# --- Run script ---
Write-Host "Running PianoMixer..." -ForegroundColor Green
& "$PythonDir\python.exe" "$Workspace\$ScriptName"

Write-Host "Setup complete!" -ForegroundColor Green
pause
