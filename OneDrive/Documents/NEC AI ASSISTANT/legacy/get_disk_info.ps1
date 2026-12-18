$c = Get-PSDrive C
$d = Get-PSDrive D

$result = [PSCustomObject]@{
    C_TotalGB = '{0:N2}' -f (($c.Used + $c.Free) / 1GB)
    C_UsedGB  = '{0:N2}' -f ($c.Used / 1GB)
    C_FreeGB  = '{0:N2}' -f ($c.Free / 1GB)
    C_UsedPct = '{0:P1}' -f ($c.Used / ($c.Used + $c.Free))
    D_TotalGB = '{0:N2}' -f (($d.Used + $d.Free) / 1GB)
    D_UsedGB  = '{0:N2}' -f ($d.Used / 1GB)
    D_FreeGB  = '{0:N2}' -f ($d.Free / 1GB)
    D_UsedPct = '{0:P1}' -f ($d.Used / ($d.Used + $d.Free))
}

$result | ConvertTo-Json -Depth 3