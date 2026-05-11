@echo off
:: Auto-Cleaner Launcher
:: Auto-elevates to admin for system temp cleaning

powershell -Command "Start-Process powershell -ArgumentList '-ExecutionPolicy Bypass -File \"%~dp0cleaner.ps1\"' -Verb RunAs"
