@echo off
chcp 65001 > nul
echo 初期セットアップを開始します...
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; & '%~dp0setup.ps1'"
pause
