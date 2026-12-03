$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$game = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Steam\steamapps\common\Toribash'
if (-not (Test-Path (Join-Path $game 'data\script'))) {
    Add-Type -AssemblyName System.Windows.Forms
    $picker = New-Object System.Windows.Forms.FolderBrowserDialog
    $picker.Description = 'Select the Toribash installation folder'
    if ($picker.ShowDialog() -ne 'OK') { throw 'No folder selected.' }
    $game = $picker.SelectedPath
}
if (-not (Test-Path (Join-Path $game 'data\script')) -or -not (Test-Path (Join-Path $game 'data\mod'))) {
    throw 'Not a Toribash installation folder.'
}
foreach ($src in @('scripts','mods')) {
    $dst = if ($src -eq 'scripts') {'script'} else {'mod'}
    Get-ChildItem (Join-Path $root "benchmarks\$src") -File | ForEach-Object {
        $destination = Join-Path (Join-Path $game "data\$dst") $_.Name
        if (Test-Path $destination) { Copy-Item $destination "$destination.euc-backup" -Force }
        Copy-Item $_.FullName $destination -Force
    }
}
Write-Host 'Installed benchmarks. In Toribash Free Play: /ls euc_t54_contact.lua or /ls euc_t59_stop_lab.lua'
