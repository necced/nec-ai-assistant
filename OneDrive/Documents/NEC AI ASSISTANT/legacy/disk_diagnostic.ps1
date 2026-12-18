$disks = Get-WmiObject Win32_LogicalDisk | Where-Object {$_.DeviceID -in 'C:', 'D:'}
foreach ($disk in $disks) {
    $totalGB = [math]::Round($disk.Size / 1GB, 2)
    $freeGB = [math]::Round($disk.FreeSpace / 1GB, 2)
    $usedGB = [math]::Round(($disk.Size - $disk.FreeSpace) / 1GB, 2)
    $pctFree = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)
    Write-Output "$($disk.DeviceID): Total=$totalGB GB, Used=$usedGB GB, Free=$freeGB GB ($pctFree% free)"
}