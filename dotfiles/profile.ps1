$env:Path = "$env:LOCALAPPDATA\mise\shims;$env:Path"
(&mise activate pwsh) | Out-String | Invoke-Expression
