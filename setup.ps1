[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8;

$antUrl = "https://dlcdn.apache.org//ant/binaries/apache-ant-1.10.15-bin.zip"
$jdkUrl = "https://download.bell-sw.com/java/25.0.2+12/bellsoft-jdk25.0.2+12-windows-amd64-full.zip"
$jreUrl = "https://download.bell-sw.com/java/25.0.2+12/bellsoft-jre25.0.2+12-windows-amd64-full.zip"

function Download-And-Extract {
    param($url, $destDir)
    
    $tempDir = Join-Path $env:TEMP (New-Guid).ToString()
    New-Item -ItemType Directory -Path $tempDir | Out-Null
    
    $zipPath = Join-Path $tempDir "download.zip"
    $extPath = Join-Path $tempDir "extracted"
    
    Write-Host "ダウンロード中: $url ..."
    Invoke-WebRequest -Uri $url -OutFile $zipPath
    
    Write-Host "展開中..."
    Expand-Archive -Path $zipPath -DestinationPath $extPath -Force
    
    # 展開先に単一のディレクトリしかない場合、それをソースディレクトリとする
    $dirs = Get-ChildItem -Path $extPath -Directory
    $files = Get-ChildItem -Path $extPath -File
    if ($dirs.Count -eq 1 -and $files.Count -eq 0) {
        $sourceDir = $dirs[0].FullName
    } else {
        $sourceDir = $extPath
    }
    
    if (Test-Path $destDir) {
        Write-Host "既存の $destDir を削除しています..."
        Remove-Item -Path $destDir -Recurse -Force
    }
    
    $parentDir = Split-Path $destDir
    if (($parentDir -ne "") -and -not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir | Out-Null
    }
    
    Write-Host "移動中: $destDir ..."
    Move-Item -Path $sourceDir -Destination $destDir -Force
    
    # クリーンアップ
    Remove-Item -Path $tempDir -Recurse -Force
    Write-Host "完了: $destDir
"
}

Write-Host "=== 初期セットアップを開始します ==="

# スクリプトのディレクトリを基準とする
$baseDir = $PSScriptRoot

Download-And-Extract -url $antUrl -destDir (Join-Path $baseDir "apache-ant")
Download-And-Extract -url $jdkUrl -destDir (Join-Path $baseDir "jdk")
Download-And-Extract -url $jreUrl -destDir (Join-Path $baseDir "workdir\jre")

Write-Host "全ての環境構築が完了しました！"
