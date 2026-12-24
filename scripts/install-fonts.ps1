# Download the fonts used by the thesis docx (Noto, and STIX Two Math for equations) from their distributors
# and install them for the current user (Windows)
# Runs on the PC when the container starts (initializeCommand in .devcontainer/devcontainer.json)
# Files that are already installed are not downloaded again
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$noto = 'https://github.com/notofonts/noto-cjk/raw/main'
$dest = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
$key = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
New-Item -ItemType Directory -Force $dest | Out-Null
$urls = @(
  "$noto/Serif/SubsetOTF/JP/NotoSerifJP-Regular.otf",
  "$noto/Serif/SubsetOTF/JP/NotoSerifJP-Bold.otf",
  "$noto/Sans/SubsetOTF/JP/NotoSansJP-Regular.otf",
  "$noto/Sans/SubsetOTF/JP/NotoSansJP-Bold.otf",
  "$noto/Sans/Mono/NotoSansMonoCJKjp-Regular.otf",
  "$noto/Sans/Mono/NotoSansMonoCJKjp-Bold.otf",
  'https://github.com/stipub/stixfonts/raw/v2.13b171/fonts/static_otf/STIXTwoMath-Regular.otf'
)
foreach ($url in $urls) {
  $name = Split-Path $url -Leaf
  $path = Join-Path $dest $name
  if (Test-Path $path) { continue }
  Write-Host "Installing font: $name"
  Invoke-WebRequest $url -OutFile "$path.part"
  Move-Item "$path.part" $path
  # Fonts installed for the current user are registered under HKCU
  New-ItemProperty -Path $key -Name "$name (OpenType)" -Value $path -PropertyType String -Force | Out-Null
}
