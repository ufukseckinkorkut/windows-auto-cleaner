# Windows Auto-Cleaner
# Safely cleans temporary files and recent shortcuts

$ErrorActionPreference = 'SilentlyContinue'

# Colors
$ColorHeader = 'Cyan'
$ColorSuccess = 'Green'
$ColorWarning = 'Yellow'
$ColorInfo = 'White'

# Stats
$DeletedTotal = 0
$SkippedTotal = 0
$FreedBytes = 0
$Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

function Write-ColorOutput {
    param([string]$Text, [string]$Color = $ColorInfo)
    Write-Host $Text -ForegroundColor $Color
}

function Format-FileSize {
    param([long]$Bytes)
    if ($Bytes -ge 1GB) { return '{0:N1} GB' -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return '{0:N1} MB' -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return '{0:N1} KB' -f ($Bytes / 1KB) }
    return '{0} B' -f $Bytes
}

function Clean-Folder {
    param(
        [string]$Path,
        [string]$DisplayName,
        [string]$Filter = '*',
        [switch]$LnkOnly
    )
    
    if (-not (Test-Path $Path)) {
        Write-ColorOutput "  $DisplayName not found, skipping..." $ColorWarning
        return
    }
    
    $Deleted = 0
    $Skipped = 0
    $Freed = 0L
    $TotalItems = 0
    
    # Count total items first for progress
    if ($LnkOnly) {
        $TotalItems = @(Get-ChildItem -Path $Path -Filter '*.lnk' -Force -ErrorAction SilentlyContinue).Count
    } else {
        $TotalItems = @(Get-ChildItem -Path $Path -Force -ErrorAction SilentlyContinue).Count
    }
    
    if ($TotalItems -eq 0) {
        Write-ColorOutput "  Cleaning $DisplayName...  empty" $ColorInfo
        return
    }
    
    Write-Host "  Cleaning $DisplayName...  " -NoNewline -ForegroundColor $ColorInfo
    
    $Progress = 0
    $ItemsProcessed = 0
    
    Get-ChildItem -Path $Path -Filter $Filter -Force -ErrorAction SilentlyContinue | ForEach-Object {
        $Item = $_
        
        # Skip non-lnk files if LnkOnly mode
        if ($LnkOnly -and $Item.Extension -ne '.lnk') {
            return
        }
        
        # Skip protected files in Recent folder
        if ($LnkOnly) {
            if ($Item.Name -eq 'desktop.ini' -or 
                $Item.Name -eq 'AutomaticDestinations' -or 
                $Item.Name -eq 'CustomDestinations') {
                return
            }
        }
        
        $Size = 0L
        if ($Item.PSIsContainer) {
            try {
                $Size = (Get-ChildItem $Item.FullName -Recurse -Force -ErrorAction SilentlyContinue | 
                        Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
                if (-not $Size) { $Size = 0L }
            } catch { $Size = 0L }
        } else {
            $Size = $Item.Length
        }
        
        try {
            Remove-Item $Item.FullName -Force -Recurse -ErrorAction Stop
            $Deleted++
            $Freed += $Size
        } catch {
            $Skipped++
        }
        
        $ItemsProcessed++
        if ($TotalItems -gt 0 -and $ItemsProcessed % 10 -eq 0) {
            $Progress = [math]::Min(100, ($ItemsProcessed / $TotalItems) * 100)
            Write-Host "`r  Cleaning $DisplayName...  [$Progress%]" -NoNewline -ForegroundColor $ColorInfo
        }
    }
    
    # Clear progress line
    Write-Host "`r  Cleaning $DisplayName...  " -NoNewline -ForegroundColor $ColorInfo
    
    $script:DeletedTotal += $Deleted
    $script:SkippedTotal += $Skipped
    $script:FreedBytes += $Freed
    
    if ($LnkOnly) {
        Write-ColorOutput "deleted $Deleted items   (lnk only)" $ColorSuccess
    } elseif ($Deleted -gt 0 -or $Skipped -gt 0) {
        Write-ColorOutput "deleted $Deleted files  ($(Format-FileSize $Freed) freed)" $ColorSuccess
    } else {
        Write-ColorOutput "empty" $ColorInfo
    }
}

# Main execution
Clear-Host
Write-ColorOutput "`n  [AUTO-CLEANER]" $ColorHeader
Write-Host ""

# Clean User Temp (use actual user profile temp to avoid admin elevation issues)
$UserTemp = "$env:LOCALAPPDATA\Temp"
Clean-Folder -Path $UserTemp -DisplayName '%TEMP%'

# Clean System Temp (requires admin)
$SystemTemp = 'C:\Windows\Temp'
Clean-Folder -Path $SystemTemp -DisplayName 'Windows\Temp'

# Clean Recent (lnk only)
$RecentPath = [Environment]::GetFolderPath('Recent')
Clean-Folder -Path $RecentPath -DisplayName 'Recent' -LnkOnly

# Summary
Write-Host ""
Write-ColorOutput "  Total freed: $(Format-FileSize $FreedBytes)" $ColorSuccess
Write-ColorOutput "  Skipped: $SkippedTotal locked files" $ColorWarning
Write-ColorOutput "  Done in $($Stopwatch.Elapsed.TotalSeconds.ToString('0.0'))s" $ColorInfo
Write-Host ""
Write-Host "  Press any key to close..."
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
