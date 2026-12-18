<#
.SYNOPSIS
Generate whitelisted key for SystemLink Enterprise.
#>

$bytes = [byte[]]::new(42)
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
try {
    $rng.GetBytes($bytes)
}
finally {
    $rng.Dispose()
}

$key = [Convert]::ToBase64String($bytes)
Write-Output "key: `"$key`""

# The bash script pipes the key into `sha512 -x` (the hashalot utility on Ubuntu),
# which hashes only the first line of input and explicitly excludes the trailing newline.
$sha512 = [System.Security.Cryptography.SHA512]::Create()
try {
    $hashBytes = $sha512.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($key))
}
finally {
    $sha512.Dispose()
}

$hash = [BitConverter]::ToString($hashBytes).Replace('-', '').ToLowerInvariant()
Write-Output "hash: `"$hash`""
