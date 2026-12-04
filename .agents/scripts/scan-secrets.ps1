$files = git diff --cached --name-only | Where-Object {
    $_ -match '\.(properties|md|sql|json)$'
}

foreach ($file in $files) {
    Write-Output "`n--- $file ---"
    Select-String -Path $file -Pattern 'password|secret|token|client-secret' |
        ForEach-Object {
            "$($_.LineNumber): " + ($_.Line -replace '(?i)(password|secret|token|client-secret)(\s*[=:]\s*).*','$1$2[REDACTED]')
        }
}