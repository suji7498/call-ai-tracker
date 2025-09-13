# Simple Git Setup Script for CallAI Tracker
# Run this script to initialize git and get setup instructions

Write-Host "CallAI Tracker Git Setup" -ForegroundColor Green
Write-Host "========================" -ForegroundColor Green

# Check if git is installed
$gitInstalled = $false
try {
    $gitVersion = git --version 2>&1
    if ($gitVersion -like "git version*") {
        $gitInstalled = $true
        Write-Host "Git is installed: $gitVersion" -ForegroundColor Green
    }
} catch {
    Write-Host "Git not found" -ForegroundColor Red
}

if (-not $gitInstalled) {
    Write-Host "Please install Git from: https://git-scm.com/download/win" -ForegroundColor Yellow
    Write-Host "Press any key to exit..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

# Initialize git if needed
if (-not (Test-Path ".git")) {
    Write-Host "Initializing Git repository..." -ForegroundColor Yellow
    git init
    git branch -M main
    Write-Host "Git repository initialized" -ForegroundColor Green
} else {
    Write-Host "Git repository already exists" -ForegroundColor Green
}

# Add and commit files
Write-Host "Adding files to Git..." -ForegroundColor Yellow
git add .
git commit -m "Initial commit: CallAI Tracker with GitHub Actions"

Write-Host ""
Write-Host "SETUP COMPLETE!" -ForegroundColor Green
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "1. Go to GitHub.com and create a new repository called 'call-ai-tracker'"
Write-Host "2. Copy and run these commands:"
Write-Host ""
Write-Host "git remote add origin https://github.com/YOUR_USERNAME/call-ai-tracker.git" -ForegroundColor White
Write-Host "git push -u origin main" -ForegroundColor White
Write-Host ""
Write-Host "3. Replace YOUR_USERNAME with your GitHub username"
Write-Host "4. GitHub Actions will automatically build APKs when you push!"
Write-Host ""
Write-Host "To create releases with APK downloads:"
Write-Host "git tag v1.0.0"
Write-Host "git push origin v1.0.0"
Write-Host ""
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")