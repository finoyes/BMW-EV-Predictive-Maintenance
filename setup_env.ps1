# setup_env.ps1

$VenvDir = "venv"

# Check if the virtual environment exists, if not, create it
if (-not (Test-Path -Path $VenvDir)) {
    Write-Host "Creating virtual environment..."
    python -m venv $VenvDir
} else {
    Write-Host "Virtual environment already exists."
}

# Activate the virtual environment
Write-Host "Activating virtual environment..."
$ActivateScript = ".\$VenvDir\Scripts\Activate.ps1"
if (Test-Path -Path $ActivateScript) {
    . $ActivateScript
    
    # Install required packages
    Write-Host "Installing dependencies..."
    pip install pandas numpy faker
    Write-Host "Setup complete. Virtual environment is ready."
} else {
    Write-Error "Failed to find activation script at $ActivateScript"
}
