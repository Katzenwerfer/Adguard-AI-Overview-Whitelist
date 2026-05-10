if (-not (Test-Path -Path '.\.ext\annoyances.txt')) {
    New-Item -Name '.ext' -ItemType Directory | Out-Null
    & curl.exe -LO --output-dir '.\.ext' 'https://github.com/AdguardTeam/AdguardFilters/raw/refs/heads/master/AnnoyancesFilter/Other/sections/annoyances.txt'
}

$content = Get-Content -Path '.\.ext\annoyances.txt' -Raw

$trimmedContent = $content | Select-String -Pattern '! Google Search - AI Overview[\s\S]+! https://github\.com/AdguardTeam/AdguardFilters/issues/197075'

$networkRules = $trimmedContent.Matches.Value | Select-String -Pattern '://.+google.+' -AllMatches

$networkWhitelist = foreach ($rule in $networkRules.Matches.Value) {
    $domain = 'www.google.com'
    if ($rule -match 'google\.\*(.+)\?') {
        "@@||$domain$($Matches[1])`$domain=$domain"
    }
}

$cosmeticRules = $trimmedContent.Matches.Value | Select-String -Pattern 'google.+?##.+' -AllMatches

$cosmeticWhitelist = foreach ($rule in $cosmeticRules.Matches.Value) {
    $domain = 'www.google.com'
    if ($rule -match '##(.+)') {
        "$domain#@#$($Matches[1])"
    }
}

$mergedWhitelist = @($networkWhitelist; $cosmeticWhitelist) -join "`r`n"

if (Test-Path -Path '.\.out\annoyances.whitelist.txt') {
    Remove-Item -Path '.\.out\annoyances.whitelist.txt'
}
elseif (-not (Test-Path -Path '.\.out')) {
    New-Item -Name '.out' -ItemType Directory | Out-Null
}

$mergedWhitelist | Set-Content -Path '.\.out\annoyances.whitelist.txt'
