<#
.SYNOPSIS
  Tries to write to every share as the current user, and shows what is allowed.
.NOTES
  Sign in as the user you want to test. Test files are removed afterwards.
#>
param(
    [string]$Server = "FILE01",
    [string[]]$Shares = @("HR", "IT", "Finance", "Security", "Public")
)

Write-Host "Testing as $(whoami)"

foreach ($share in $Shares) {
    $file = "\\$Server\$share\access-test-$([guid]::NewGuid()).txt"
    try {
        "access test" | Out-File -FilePath $file -ErrorAction Stop
        Remove-Item -Path $file -ErrorAction SilentlyContinue
        $result = "Allowed"
        $detail = ""
    }
    catch {
        # Keep the message: "access denied" and "server not found" are not the same result.
        $result = "Failed"
        $detail = $_.Exception.Message
    }
    [pscustomobject]@{ Share = $share; Write = $result; Detail = $detail }
}
