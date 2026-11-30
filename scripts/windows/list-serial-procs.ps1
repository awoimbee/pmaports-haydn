Get-CimInstance Win32_Process |
    Where-Object { $_.CommandLine -match 'serial-read|serial-loopback|COM4' } |
    Select-Object ProcessId, Name, CommandLine |
    Format-List
