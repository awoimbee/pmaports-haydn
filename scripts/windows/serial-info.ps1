Get-CimInstance Win32_PnPEntity |
    Where-Object { $_.Name -match 'COM\d+|CH340|USB-SERIAL|Serial' } |
    Select-Object Name, DeviceID, Status, Manufacturer |
    Format-List
Get-CimInstance Win32_SerialPort |
    Format-List DeviceID, Name, Description, ProviderType, MaxBaudRate
