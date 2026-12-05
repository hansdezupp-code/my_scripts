# Get the list of all saved Wi-Fi profiles
$profiles = netsh wlan show profiles | Select-String -Pattern ':\s*(.*)' | ForEach-Object { $_.Matches.Groups[1].Value.Trim() }
# Create an empty array for results
$results = @()
# Loop through each profile and get its password
foreach ($name in $profiles) {
    # Skip empty lines and service headers
    if ($name -and $name -notmatch 'Profiles|Users|Group') {
        $detail = netsh wlan show profile name="$name" key=clear
        $passwordLine = $detail | Select-String "Key Content"
        
        if ($passwordLine) {
            # Extract the password after the colon
            $password = ($passwordLine -split ':', 2)[1].Trim()
        } else {
            $password = "No password (open network or no rights)"
        }
        
        # Add result to the array
        $results += [PSCustomObject]@{
            'Network' = $name
            'Password' = $password
        }
    }
}
# Output the result as a nice table
$results | Format-Table -AutoSize
# (Optional) Save to a file on the desktop
$results | Out-File "$env:USERPROFILE\Desktop\wifi_passwords.txt" -Encoding UTF8
