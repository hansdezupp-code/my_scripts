# Get the list of all saved Wi-Fi profiles
$profiles = netsh wlan show profiles | Select-String -Pattern ':\s*(.*)' | ForEach-Object { $_.Matches.Groups[1].Value.Trim() }
# Create an empty array for results
$results = @()
# Loop through each profile and get its password
foreach ($name in $profiles) {
    # Skip empty lines and headers
    if ($name -and $name.Length -gt 0 -and $name -ne '--------') {
        $detail = netsh wlan show profile name="$name" key=clear
        # Look for the password line (matches both languages)
        $passwordLine = $detail | Select-String "Key Content|Содержимое ключа"
        if ($passwordLine) {
            # Convert the line to string, then split by the LAST colon to get the password
            # This handles variable spaces between the word and the colon
            $lineStr = $passwordLine.ToString()
            $password = $lineStr.Substring($lineStr.LastIndexOf(':') + 1).Trim()
        } else {
            $password = "N/A"
        }
        # Add result to the array
        $results += [PSCustomObject]@{
            'Network' = $name
            'Password' = $password
        }
    }
}
# Output the result as a table
$results | Format-Table -AutoSize
# Save to a file on the desktop
$results | Out-File "$env:USERPROFILE\Desktop\wifi_passwords.txt" -Encoding UTF8
