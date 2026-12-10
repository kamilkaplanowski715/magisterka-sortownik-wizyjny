param(
    [string]$Pilot = "$env:LOCALAPPDATA/Magisterka-SysML/Pilot-0.63.1",
    [string]$Java,
    [string[]]$Modele
)

$ErrorActionPreference = 'Stop'
$OutputEncoding = [Text.UTF8Encoding]::new($false)
if (-not $Java) {
    $availableJava = Get-Command java -ErrorAction SilentlyContinue
    if ($availableJava) {
        $Java = $availableJava.Source
    } else {
        $Java = 'C:/Program Files/ProsysOPC/Prosys OPC UA Forge/jre/bin/java.exe'
    }
}
$javaPath = (Get-Item -LiteralPath $Java).FullName
$kernel = (Get-Item -LiteralPath (Join-Path $Pilot 'jupyter-sysml-kernel-0.63.1-all.jar')).FullName
$library = (Get-Item -LiteralPath (Join-Path $Pilot 'sysml.library')).FullName
if (-not $Modele) {
    $Modele = (Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.sysml' -File | Sort-Object Name).FullName
}
if (-not $Modele) { throw 'Brak plikow .sysml do sprawdzenia.' }

$failure = $false
foreach ($model in $Modele) {
    $file = Get-Item -LiteralPath $model
    $inputText = Get-Content -Raw -Encoding UTF8 -LiteralPath $file.FullName
    $commands = @('%', $inputText, '%', '%exit')
    $consoleOutput = $commands | & $javaPath '-Dfile.encoding=UTF-8' -cp $kernel org.omg.sysml.interactive.SysMLInteractive $library
    $result = (($consoleOutput | Out-String) -split '(?m)^1> ', 2)[-1].Trim()
    $status = $LASTEXITCODE
    if ($status -eq 0 -and $result -match '^Package [^\r\n]+ \([0-9a-fA-F-]{36}\)\s+2>\s*$') {
        Write-Output ("OK   {0}  (bez diagnostyk modelu)" -f $file.Name)
    } else {
        $failure = $true
        Write-Output ("BLAD {0}" -f $file.Name)
        Write-Output $result
    }
}
if ($failure) { exit 1 }
exit 0
