if (-not (Test-Path -Path '.\.ext\annoyances.txt')) {
    New-Item -Name '.ext' -ItemType Directory | Out-Null
    & curl.exe -LO --output-dir '.\.ext' 'https://github.com/AdguardTeam/AdguardFilters/raw/refs/heads/master/AnnoyancesFilter/Other/sections/annoyances.txt'
}

$content = Get-Content -Path '.\.ext\annoyances.txt' -Raw

$trimmedContent = $content | Select-String -Pattern 'static const std::initializer_list <param_decl_s> params_to_build[\s\S]+for \( auto& decl : params_to_build \)'

$configEntries = $trimmedContent.Matches.Value | Select-String -Pattern '(?:ConfigEntry|Keybind)\s*\([\s\S]+?(?=\),)\),(?=\r\n)' -AllMatches

$normalizedEntries = foreach ($entry in $configEntries.Matches.Value) {
    if ($entry -match 'ConfigEntry\s*\(([^,]+),\s*L"([\s\S]+?(?=" ?,)" ?,)\s*([^,]+),\s*L"([^"]+)",\s*L"([^"]+)"\),') {
        [PSCustomObject]@{
            Parameter   = $Matches[1] -replace '([^\s]+)(?:\s*([^\s]+))?', '$1$2'
            Description = $Matches[2] -replace '([^"]+)"(?:\s*L"([^"]+)")?(?:\s*L"([^"]+)")?,', '$1$2$3'
            IniFile     = $Matches[3]
            Section     = $Matches[4]
            Key         = $Matches[5]
        }
    }
    elseif ($entry -match 'Keybind\s*\( ?&([^,]+),\s*L"([\s\S]+?(?=" ?,)" ?,)\s*([^,]+),\s*L"([^"]+)"\),') {
        [PSCustomObject]@{
            Parameter   = $Matches[1] -replace '([^\s]+)(?:\s*([^\s]+))?', '$1$2'
            Description = $Matches[2] -replace '([^"]+)"(?:\s*L"([^"]+)")?(?:\s*L"([^"]+)")?,', '$1$2$3'
            IniFile     = $Matches[3]
            Section     = $Matches[4]
            Key         = $Matches[5]
        }
    }
}

if (Test-Path -Path '.\.out\annoyances.whitelist.txt') {
    Remove-Item -Path '.\.out\annoyances.whitelist.txt'
}
elseif (-not (Test-Path -Path '.\.out')) {
    New-Item -Name '.out' -ItemType Directory | Out-Null
}

$normalizedEntries | Export-Csv -Path '.\.out\annoyances.whitelist.txt'
