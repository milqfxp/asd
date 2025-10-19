# Skrypt instalacyjny dla aplikacji Real-Time Voice Cloning
$OutputEncoding = [System.Text.Encoding]::UTF8

# Funkcja do wyświetlania komunikatów
function Write-Log {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host "[INSTALLER] $Message" -ForegroundColor $Color
}

# --- Krok 1: Sprawdzenie Pythona ---
Write-Log "Krok 1: Sprawdzanie, czy Python jest zainstalowany..." -Color "Cyan"
$pythonExists = Get-Command python -ErrorAction SilentlyContinue
if (-not $pythonExists) {
    Write-Log "BŁĄD: Nie znaleziono Pythona w Twoim systemie." -Color "Red"
    Write-Log "Proszę zainstalować Pythona 3.9 z oficjalnej strony: https://www.python.org/downloads/" -Color "Yellow"
    Write-Log "Upewnij się, że podczas instalacji zaznaczyłeś opcję 'Add Python to PATH'." -Color "Yellow"
    exit 1
}
Write-Log "Znaleziono Pythona. Przechodzę dalej." -Color "Green"

# --- Krok 2: Tworzenie środowiska wirtualnego ---
Write-Log "Krok 2: Tworzenie środowiska wirtualnego..." -Color "Cyan"
if (Test-Path ".venv") {
    Write-Log "Środowisko wirtualne już istnieje." -Color "Yellow"
} else {
    python -m venv .venv
    Write-Log "Środowisko wirtualne zostało utworzone." -Color "Green"
}

# --- Krok 3: Aktywacja środowiska i instalacja zależności ---
Write-Log "Krok 3: Instalowanie zależności (może to potrwać kilka minut)..." -Color "Cyan"
# Aktywacja środowiska wirtualnego
. .\.venv\Scripts\Activate.ps1

# Instalacja `uv` do zarządzania pakietami
pip install -U uv

# Instalacja zależności
$requirements = @(
    "inflect==5.3.0",
    "librosa==0.9.2",
    "matplotlib==3.5.1",
    "numpy<2",
    "Pillow==8.4.0",
    "PyQt5==5.15.6",
    "scikit-learn==1.0.2",
    "scipy>=1.7",
    "setuptools<=80.8.0",
    "sounddevice==0.4.3",
    "soundfile==0.10.3.post1",
    "tqdm==4.62.3",
    "umap-learn==0.5.2",
    "Unidecode==1.3.2",
    "urllib3==1.26.7",
    "visdom==0.1.8.9",
    "webrtcvad==2.0.10",
    "torch==1.10.2+cpu -f https://download.pytorch.org/whl/torch_stable.html"
)

foreach ($package in $requirements) {
    Write-Log "Instalowanie $package..."
    uv pip install $package
    if ($LASTEXITCODE -ne 0) {
        Write-Log "BŁĄD: Nie udało się zainstalować pakietu $package." -Color "Red"
        exit 1
    }
}
Write-Log "Wszystkie zależności zostały zainstalowane." -Color "Green"

# --- Krok 4: Pobieranie modeli ---
Write-Log "Krok 4: Pobieranie wytrenowanych modeli..." -Color "Cyan"
$modelsDir = ".\saved_models\default"
if (-not (Test-Path $modelsDir)) {
    New-Item -ItemType Directory -Force -Path $modelsDir
}

# Instalacja gdown do pobierania z Google Drive
pip install gdown

# Pobieranie modeli
$folderUrl = "https://drive.google.com/drive/folders/11DFU_JBGet_HEwUoPZGDfe-fDZ42eqiG"
gdown --folder $folderUrl -O $modelsDir

Write-Log "Modele zostały pobrane." -Color "Green"

# --- Krok 5: Sprawdzenie FFmpeg ---
Write-Log "Krok 5: Sprawdzanie, czy FFmpeg jest zainstalowany..." -Color "Cyan"
$ffmpegExists = Get-Command ffmpeg -ErrorAction SilentlyContinue
if (-not $ffmpegExists) {
    Write-Log "OSTRZEŻENIE: Nie znaleziono FFmpeg." -Color "Yellow"
    Write-Log "Aplikacja może nie działać poprawnie bez FFmpeg." -Color "Yellow"
    Write-Log "Pobierz go z https://ffmpeg.org/download.html i dodaj do ścieżki systemowej (PATH)." -Color "Yellow"
} else {
    Write-Log "Znaleziono FFmpeg." -Color "Green"
}

# --- Krok 6: Tworzenie skrótu na pulpicie ---
Write-Log "Krok 6: Tworzenie skrótu na pulpicie..." -Color "Cyan"
$desktopPath = [System.Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktopPath "Voice Clone Toolbox.lnk"
$targetPath = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
$arguments = """$PSScriptRoot\demo_toolbox.py"""
$workingDir = $PSScriptRoot

$wshell = New-Object -ComObject WScript.Shell
$shortcut = $wshell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $targetPath
$shortcut.Arguments = $arguments
$shortcut.WorkingDirectory = $workingDir
$shortcut.Save()

Write-Log "Skrót został utworzony na pulpicie." -Color "Green"

# --- Zakończenie ---
Write-Log "Instalacja zakończona pomyślnie!" -Color "Green"
Write-Log "Możesz teraz uruchomić aplikację za pomocą skrótu 'Voice Clone Toolbox' na pulpicie."
