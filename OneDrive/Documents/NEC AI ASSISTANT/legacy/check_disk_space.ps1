Get-PSDrive C, D | Select-Object Name, Used, Free,
    @{Name='UsedGB';Expression={[math]::Round($_.Used/1GB,2)}},
    @{Name='FreeGB';Expression={[math]::Round($_.Free/1GB,2)}},
    @{Name='TotalGB';Expression={[math]::Round(($_.Used+$_.Free)/1GB,2)}},
    @{Name='PctUsed';Expression={[math]::Round($_.Used/($_.Used+$_.Free)*100,1)}} | Format-Table -AutoSize