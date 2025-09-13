# CallAI Tracker - Git Repository Setup Script (PowerShell)
# This script helps you initialize and push your project to GitHub

Write-Host "CallAI Tracker - Git Setup" -ForegroundColor Green
Write-Host "==============================" -ForegroundColor Green

# Check if git is available
try {
    git --version | Out-Null
} catch {
    Write-Host "Git is not installed. Please install Git first." -ForegroundColor Red
    exit 1
}

# Initialize git repository if not already done
if (-not (Test-Path ".git")) {
    Write-Host "Initializing Git repository..." -ForegroundColor Yellow
    git init
    git branch -M main
} else {
    Write-Host "Git repository already initialized" -ForegroundColor Green
}

# Add all files
Write-Host "Adding files to Git..." -ForegroundColor Yellow
git add .

# Create initial commit
Write-Host "Creating initial commit..." -ForegroundColor Yellow
git commit -m "Initial commit: CallAI Tracker with GitHub Actions"

# Check if remote origin exists
try {
    git remote get-url origin | Out-Null
    Write-Host "Remote origin already configured" -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "To push to GitHub, you need to add a remote origin." -ForegroundColor Cyan
    Write-Host "First, create a new repository on GitHub, then run:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "git remote add origin https://github.com/yourusername/call-ai-tracker.git" -ForegroundColor White
    Write-Host "git push -u origin main" -ForegroundColor White
    Write-Host ""
    Write-Host "Replace 'yourusername' with your actual GitHub username" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Git setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Create a new repository on GitHub"
Write-Host "2. Add the remote origin (see command above)"
Write-Host "3. Push your code: git push -u origin main"
Write-Host "4. GitHub Actions will automatically build APKs on every push!"
Write-Host ""
Write-Host "To create a release:" -ForegroundColor Magenta
Write-Host "git tag v1.0.0"
Write-Host "git push origin v1.0.0"
Write-Host ""

# Pause to let user read the output
Write-Host "Press any key to continue..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")