# Trae Notification System - GitHub Upload Script
# PowerShell version for better cross-platform support

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "    Trae Notification System" -ForegroundColor Yellow
Write-Host "    GitHub Upload Script" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if git is available
try {
    $gitVersion = git --version 2>$null
    Write-Host "✓ Git found: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Error: Git is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Git first: https://git-scm.com/" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Check if we're in a git repository
try {
    git status *>$null
    Write-Host "✓ Git repository detected" -ForegroundColor Green
} catch {
    Write-Host "✗ Error: Not in a Git repository" -ForegroundColor Red
    Write-Host "Please run this script from the project root directory" -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "Current project status:" -ForegroundColor Cyan
git status --short
Write-Host ""

# Prompt for GitHub repository URL
do {
    $repoUrl = Read-Host "Enter your GitHub repository URL (e.g., https://github.com/username/trae-notification-system.git)"
    if ([string]::IsNullOrWhiteSpace($repoUrl)) {
        Write-Host "Repository URL cannot be empty. Please try again." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($repoUrl))

Write-Host ""
Write-Host "Adding remote repository..." -ForegroundColor Cyan

# Add or update remote origin
try {
    git remote add origin $repoUrl 2>$null
    Write-Host "✓ Remote 'origin' added successfully" -ForegroundColor Green
} catch {
    Write-Host "Remote 'origin' already exists, updating..." -ForegroundColor Yellow
    git remote set-url origin $repoUrl
    Write-Host "✓ Remote 'origin' updated successfully" -ForegroundColor Green
}

Write-Host ""
Write-Host "Setting main branch..." -ForegroundColor Cyan
git branch -M main
Write-Host "✓ Branch set to 'main'" -ForegroundColor Green

Write-Host ""
Write-Host "Pushing to GitHub..." -ForegroundColor Cyan
Write-Host "This may take a moment..." -ForegroundColor Yellow

$pushResult = git push -u origin main 2>&1
$pushSuccess = $LASTEXITCODE -eq 0

if ($pushSuccess) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "    SUCCESS! Project uploaded to GitHub" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    
    $repoWebUrl = $repoUrl -replace '\.git$', ''
    Write-Host "Your repository is now available at:" -ForegroundColor Cyan
    Write-Host $repoWebUrl -ForegroundColor Blue
    Write-Host ""
    
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Visit your repository on GitHub" -ForegroundColor White
    Write-Host "2. Add repository topics/tags" -ForegroundColor White
    Write-Host "3. Create your first release" -ForegroundColor White
    Write-Host "4. Share with the community!" -ForegroundColor White
    Write-Host ""
    
    # Send notification
    try {
        python notification_script.py "GitHub Upload Complete" "Trae Notification System successfully uploaded to GitHub!" 2>$null
    } catch {
        try {
            python simple_notify.py "GitHub Upload Complete" "Trae Notification System successfully uploaded to GitHub!" 2>$null
        } catch {
            # Fallback to PowerShell notification on Windows
            if ($IsWindows -or $env:OS -eq "Windows_NT") {
                try {
                    New-BurntToastNotification -Text "GitHub Upload Complete", "Trae Notification System successfully uploaded to GitHub!" -AppLogo $null 2>$null
                } catch {
                    Write-Host "✓ Upload complete (notification failed)" -ForegroundColor Yellow
                }
            }
        }
    }
} else {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Red
    Write-Host "    Upload failed!" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Red
    Write-Host ""
    
    Write-Host "Error details:" -ForegroundColor Red
    Write-Host $pushResult -ForegroundColor Red
    Write-Host ""
    
    Write-Host "Common solutions:" -ForegroundColor Cyan
    Write-Host "1. Check your GitHub credentials" -ForegroundColor White
    Write-Host "2. Verify repository URL is correct" -ForegroundColor White
    Write-Host "3. Ensure you have push permissions" -ForegroundColor White
    Write-Host "4. Try using SSH instead of HTTPS" -ForegroundColor White
    Write-Host "5. Check if repository already exists and has content" -ForegroundColor White
    Write-Host ""
    Write-Host "For detailed help, see: GITHUB_UPLOAD_GUIDE.md" -ForegroundColor Yellow
}

Write-Host ""
Read-Host "Press Enter to exit"