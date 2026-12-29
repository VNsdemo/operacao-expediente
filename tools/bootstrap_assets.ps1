$ErrorActionPreference = "Stop"

# Downloads the two Poly Molly models used by the first prototype.
# Run from the repository root with Windows PowerShell 5.1 or newer.

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$AssetDirectory = Join-Path $ProjectRoot "assets\3d\conveyor-works"
New-Item -ItemType Directory -Force -Path $AssetDirectory | Out-Null

$McpUrl = "https://polymolly.dev/mcp"

function Invoke-PolyMollyBuild {
    param(
        [Parameter(Mandatory = $true)][string]$AssetId,
        [Parameter(Mandatory = $true)][string]$Destination
    )

    $payload = @{
        jsonrpc = "2.0"
        id = 1
        method = "tools/call"
        params = @{
            name = "build_asset"
            arguments = @{
                id = $AssetId
                format = "glb"
            }
        }
    }

    $response = Invoke-RestMethod -Uri $McpUrl -Method Post -ContentType "application/json" -Headers @{ Accept = "application/json" } -Body ($payload | ConvertTo-Json -Depth 20 -Compress)
    $raw = $response | ConvertTo-Json -Depth 40 -Compress
    $urlMatches = [regex]::Matches($raw, 'https?://[^"\s\\<>]+')

    $downloadUrl = $null
    foreach ($match in $urlMatches) {
        $candidate = $match.Value.TrimEnd(".", ",", ")", "]")
        if ($candidate -match '(?i)\.glb(\?|$)|download') {
            $downloadUrl = $candidate
            break
        }
    }

    if (-not $downloadUrl) {
        throw "A API não retornou um link GLB reconhecível para '$AssetId'."
    }

    Invoke-WebRequest -Uri $downloadUrl -OutFile $Destination -UseBasicParsing

    $bytes = [System.IO.File]::ReadAllBytes($Destination)
    if ($bytes.Length -lt 12 -or [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "glTF") {
        Remove-Item $Destination -Force -ErrorAction SilentlyContinue
        throw "O download de '$AssetId' não é um GLB válido."
    }

    Write-Host ("OK  {0}  ({1:N0} KB)" -f (Split-Path $Destination -Leaf), ($bytes.Length / 1KB)) -ForegroundColor Green
}

$assets = @(
    @{ Id = "press-machine"; File = "press-machine.glb" },
    @{ Id = "belt-straight"; File = "belt-straight.glb" }
)

foreach ($asset in $assets) {
    $destination = Join-Path $AssetDirectory $asset.File
    if (Test-Path $destination) {
        $bytes = [System.IO.File]::ReadAllBytes($destination)
        if ($bytes.Length -ge 12 -and [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -eq "glTF") {
            Write-Host ("SKIP  {0} já existe e é válido." -f $asset.File) -ForegroundColor DarkGray
            continue
        }
    }

    Write-Host ("Baixando {0}..." -f $asset.Id) -ForegroundColor Cyan
    Invoke-PolyMollyBuild -AssetId $asset.Id -Destination $destination
}

Write-Host ""
Write-Host "Assets do protótipo prontos em: $AssetDirectory" -ForegroundColor Cyan
