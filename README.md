# Windows Auto-Cleaner

A simple, safe double-clickable tool to clean temporary files and recent shortcuts on Windows.

## Features

- **One-click execution** - Just double-click `Run-Cleaner.bat`
- **Automatic UAC elevation** - Prompts for admin when needed
- **Colored console output** - Clear, readable progress and stats
- **Safe Recent cleaning** - Only deletes `.lnk` shortcuts, preserves system files
- **Silent error handling** - Skips locked/in-use files without errors
- **Accurate statistics** - Shows deleted count, skipped files, and freed space

## What Gets Cleaned

| Location | Path | Notes |
|----------|------|-------|
| User Temp | `%LOCALAPPDATA%\Temp` | User temporary files |
| System Temp | `C:\Windows\Temp` | Requires admin privileges |
| Recent Files | `%AppData%\Microsoft\Windows\Recent` | Only `.lnk` shortcut files |

### Recent Folder Safety

The Recent folder cleaner is designed to be safe:
- ✅ **Deletes**: `.lnk` shortcut files only
- ❌ **Never deletes**: `desktop.ini`, `AutomaticDestinations`, `CustomDestinations`
- ❌ **No registry edits**
- ❌ **No shell or permission changes**

## Usage

### Quick Start
1. Download the files
2. Double-click `Run-Cleaner.bat`
3. Approve the UAC prompt (required for System Temp)
4. View the cleaning progress and stats
5. Press any key to close

### Desktop Shortcut
To create a desktop shortcut for easy access:
- Double-click `Create-Shortcut.bat`
- An "Auto-Cleaner" shortcut will appear on your desktop

## Example Output

```
  [AUTO-CLEANER]

  Cleaning %TEMP%...        deleted 143 files  (87.4 MB freed)
  Cleaning Windows\Temp...  deleted  22 files  (12.1 MB freed)
  Cleaning Recent...        deleted  58 items   (lnk only)

  Total freed: 99.5 MB
  Skipped: 12 locked files
  Done in 1.2s

  Press any key to close...
```

## Requirements

- Windows 7 or later
- PowerShell (included with Windows)
- Administrator access (for System Temp cleaning)

## Safety

- **No registry modifications**
- **No permission changes** (no `icacls`)
- **No shell mapping changes**
- Locked/in-use files are silently skipped
- Only deletes files in specified temp locations

## Files

- `cleaner.ps1` - Main PowerShell cleaning script
- `Run-Cleaner.bat` - Launcher with automatic UAC elevation
- `Create-Shortcut.bat` - Creates a desktop shortcut

## License

Free to use and modify.
