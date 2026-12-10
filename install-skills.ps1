# UNIGRAN Skills - instalador 100% com fontes publicas (Windows PowerShell 5.1+)
# Uso dentro do projeto:
# powershell -NoProfile -ExecutionPolicy Bypass -File "C:\...\UNIGRAN-Skills-Completo\install-skills.ps1" -ProjectPath (Get-Location).Path
# Nao utiliza GitHub CLI, autenticacao ou repositorios privados.
[CmdletBinding()]
param(
    [string]$ProjectPath = (Get-Location).Path,
    [switch]$Force,
    [switch]$SkipMatt,
    [switch]$SkipECC,
    [switch]$SkipGraphify,
    [switch]$SkipExtras,
    [switch]$NoAgentInstructions
)

$ErrorActionPreference = 'Stop'

$mattSkills = @(
    'ask-matt', 'code-review', 'codebase-design', 'diagnosing-bugs', 'domain-modeling',
    'grill-me', 'grill-with-docs', 'grilling', 'handoff', 'implement-spec', 'implement',
    'improve-codebase-architecture', 'pr', 'prototype', 'research', 'retro',
    'setup-matt-pocock-skills', 'tdd', 'teach', 'to-questionnaire', 'to-spec',
    'to-tickets', 'triage', 'wait-what', 'wayfinder', 'wizard', 'writing-for-agents'
)
$eccSkills = @(
    'coding-standards', 'frontend-patterns', 'backend-patterns', 'typescript-patterns',
    'api-design', 'change-impact', 'search-first', 'hexagonal-architecture',
    'design-system', 'frontend-design-direction', 'react-patterns', 'react-performance',
    'frontend-a11y', 'browser-qa', 'dashboard-builder', 'postgres-patterns',
    'database-migrations', 'redis-patterns', 'docker-patterns', 'deployment-patterns',
    'mcp-server-patterns', 'api-connector-builder', 'security-review', 'tdd-workflow',
    'e2e-testing', 'verification-loop', 'production-audit', 'context-budget',
    'strategic-compact', 'cost-aware-llm-pipeline'
)

$extraGroups = @(
    @{ Label = 'n8n'; Url = 'https://codeload.github.com/czlonkowski/n8n-skills/zip/f370a6c7085e52ed9749c53820ff495584ecfbf2'; Names = @('n8n-workflow-patterns', 'n8n-expression-syntax', 'n8n-code-javascript', 'n8n-code-python', 'n8n-validation-expert', 'n8n-node-configuration', 'n8n-mcp-tools-expert', 'n8n-error-handling', 'n8n-self-hosting', 'n8n-subworkflows'); Root = $null },
    @{ Label = 'supabase'; Url = 'https://codeload.github.com/supabase/agent-skills/zip/c9be0e931b7930f7d02126d04774d904c381e7d7'; Names = @('supabase', 'supabase-postgres-best-practices'); Root = $null },
    @{ Label = 'vercel'; Url = 'https://codeload.github.com/vercel-labs/agent-skills/zip/5a37a6329fbad3666c3207392a6a7c0110e92efb'; Names = @('vercel-react-best-practices', 'vercel-composition-patterns', 'web-design-guidelines', 'vercel-optimize'); Root = $null },
    @{ Label = 'marketing'; Url = 'https://codeload.github.com/coreyhaines31/marketingskills/zip/e3c5fbbd53ff1d45fd9e868025a78f23064383e3'; Names = @('seo-audit', 'ai-seo', 'analytics', 'conversion-tracking', 'cro', 'copywriting', 'programmatic-seo', 'schema', 'site-architecture', 'attribution'); Root = $null },
    @{ Label = 'anthropic'; Url = 'https://codeload.github.com/anthropics/skills/zip/c82f95bc9d46711013adb11f692bcd915f559ce0'; Names = @('frontend-design', 'xlsx', 'pdf', 'docx', 'pptx'); Root = $null },
    @{ Label = 'unigran'; Url = 'https://codeload.github.com/marketingead/unigran-skills-bootstrap/zip/refs/heads/main'; Names = @('unigran-design-system', 'unigran-dashboard', 'unigran-auth', 'unigran-data-reconciliation', 'unigran-rd-station', 'unigran-infrastructure', 'unigran-email-design', 'unigran-data-security', 'unigran-router'); Root = $null }
)

function Get-ExtraSkillRelativePath {
    param([string]$Name)
    switch ($Name) {
        'vercel-react-best-practices' { $Name = 'react-best-practices' }
        'vercel-composition-patterns' { $Name = 'composition-patterns' }
    }
    return "skills/$Name"
}

function Get-ExtraSkillPath {
    param([string]$Root, [string]$Name)
    return (Join-Path $Root (Get-ExtraSkillRelativePath -Name $Name))
}

if (-not (Test-Path -LiteralPath $ProjectPath)) {
    New-Item -ItemType Directory -Path $ProjectPath -Force | Out-Null
}
$project = (Resolve-Path -LiteralPath $ProjectPath).Path
$temp = Join-Path ([System.IO.Path]::GetTempPath()) ("us-" + [guid]::NewGuid().ToString('N').Substring(0, 12))
New-Item -ItemType Directory -Path $temp -Force | Out-Null

# GitHub usa TLS 1.2 para os downloads ZIP (necessario em algumas maquinas com Windows PowerShell 5.1).
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

function Test-NeedsGroup {
    param([string[]]$Names)
    if ($Force) { return $true }
    foreach ($name in $Names) {
        if (-not (Test-Path -LiteralPath (Join-Path $project ".agents/skills/$name"))) {
            return $true
        }
    }
    return $false
}

function Receive-PublicArchive {
    param([string]$Label, [string]$Url, [string[]]$IncludePaths)
    if (-not $IncludePaths -or $IncludePaths.Count -eq 0) { throw "Nenhum caminho selecionado para $Label." }
    $archive = Join-Path $temp ($Label + '.zip')
    $extract = Join-Path $temp ($Label + '-unpacked')
    Write-Host "Baixando $Label da fonte publica oficial..."
    try {
        Invoke-WebRequest -Uri $Url -OutFile $archive -UseBasicParsing -ErrorAction Stop
    } catch {
        throw "Falha ao baixar $Label diretamente da web. Verifique internet e firewall. Detalhe: $($_.Exception.Message)"
    }
    # Extrai somente as pastas selecionadas, sem o longo prefixo GitHub.
    # Nao usa Expand-Archive: seu rollback pode ocultar o erro original no PS 5.1.
    Write-Host "Extraindo apenas as skills selecionadas de $Label..."
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Directory]::CreateDirectory($extract) | Out-Null
    $basePath = [IO.Path]::GetFullPath($extract).TrimEnd([char]'\') + '\'
    $zip = $null
    $extracted = 0
    try {
        $zip = [IO.Compression.ZipFile]::OpenRead($archive)
        foreach ($entry in $zip.Entries) {
            $entryName = $entry.FullName
            $slash = $entryName.IndexOf('/')
            if ($slash -lt 0 -or $slash -eq ($entryName.Length - 1)) { continue }
            $relative = $entryName.Substring($slash + 1)
            if ($relative.EndsWith('/')) { continue }
            $selected = $false
            foreach ($prefix in $IncludePaths) {
                if ($relative.Equals($prefix, [StringComparison]::Ordinal) -or $relative.StartsWith(($prefix + '/'), [StringComparison]::Ordinal)) {
                    $selected = $true
                    break
                }
            }
            if (-not $selected) { continue }
            if ($relative.Contains('\') -or $relative.Contains(':') -or ($relative.Split('/') -contains '..') -or ($relative.Split('/') -contains '.')) {
                throw "Caminho ZIP inseguro: $relative"
            }
            $destination = [IO.Path]::GetFullPath((Join-Path $extract ($relative.Replace('/', '\'))))
            if (-not $destination.StartsWith($basePath, [StringComparison]::OrdinalIgnoreCase)) {
                throw "Caminho ZIP fora da pasta temporaria: $relative"
            }
            [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($destination)) | Out-Null
            # CreateNew tambem detecta entradas duplicadas (inclusive diferencas de caixa no Windows).
            $inputStream = $entry.Open()
            try {
                $outputStream = [IO.File]::Open($destination, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
                try { $inputStream.CopyTo($outputStream) } finally { $outputStream.Dispose() }
            } finally { $inputStream.Dispose() }
            $extracted += 1
        }
        if ($extracted -eq 0) { throw "Nenhum arquivo selecionado encontrado." }
    } catch {
        throw "Falha na extracao de $Label. Arquivo: $entryName. Detalhe: $($_.Exception.Message)"
    } finally {
        if ($null -ne $zip) { $zip.Dispose() }
    }
    return $extract
}

$installed = 0
$preserved = 0
$backupDir = Join-Path $project ('.unigran-skills-backup/' + (Get-Date -Format 'yyyyMMdd-HHmmss'))

function Install-SkillFolder {
    param([string]$From, [string]$To, [string]$Name)
    if (-not (Test-Path -LiteralPath (Join-Path $From 'SKILL.md'))) {
        throw "Origem sem SKILL.md: $Name ($From)"
    }
    if (Test-Path -LiteralPath $To) {
        if (-not $Force) {
            Write-Host "[OK] Preservada: $Name"
            $script:preserved += 1
            return
        }
        $rel = $To.Substring($project.Length).TrimStart([char]'\', [char]'/')
        $backup = Join-Path $backupDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $backup) -Force | Out-Null
        Copy-Item -LiteralPath $To -Destination $backup -Recurse -Force
        Remove-Item -LiteralPath $To -Recurse -Force
        Write-Host "[BACKUP] $backup"
    }
    New-Item -ItemType Directory -Path (Split-Path -Parent $To) -Force | Out-Null
    Copy-Item -LiteralPath $From -Destination $To -Recurse
    $script:installed += 1
    Write-Host "[INSTALADA] $Name"
}

try {
    $mattRoot = $null
    $eccRoot = $null
    $graphifyRoot = $null

    if (-not $SkipMatt -and (Test-NeedsGroup -Names $mattSkills)) {
        $mattPaths = @($mattSkills | ForEach-Object { "skills/engineering/$_"; "skills/productivity/$_" })
        $mattRoot = Receive-PublicArchive -Label 'Matt-Pocock' -Url 'https://codeload.github.com/mattpocock/skills/zip/refs/heads/main' -IncludePaths $mattPaths
        foreach ($name in $mattSkills) {
            $src = Join-Path $mattRoot "skills/engineering/$name"
            if (-not (Test-Path -LiteralPath $src)) { $src = Join-Path $mattRoot "skills/productivity/$name" }
            if (-not (Test-Path -LiteralPath (Join-Path $src 'SKILL.md'))) { throw "Skill Matt ausente: $name" }
        }
    }
    if (-not $SkipECC -and (Test-NeedsGroup -Names $eccSkills)) {
        $eccPaths = @($eccSkills | ForEach-Object { "skills/$_" })
        $eccRoot = Receive-PublicArchive -Label 'ECC' -Url 'https://codeload.github.com/affaan-m/ECC/zip/refs/heads/main' -IncludePaths $eccPaths
        foreach ($name in $eccSkills) {
            if (-not (Test-Path -LiteralPath (Join-Path $eccRoot "skills/$name/SKILL.md"))) {
                throw "Skill ECC ausente: $name"
            }
        }
    }

    $graphCurrent = Join-Path $project '.agents/skills/graphify'
    $graphLegacy = Join-Path $project '.codex/skills/graphify'
    $needGraphify = $Force -or (-not (Test-Path -LiteralPath $graphCurrent) -and -not (Test-Path -LiteralPath $graphLegacy))
    if (-not $SkipGraphify -and $needGraphify) {
        $graphifyRoot = Receive-PublicArchive -Label 'Graphify' -Url 'https://codeload.github.com/Graphify-Labs/graphify/zip/refs/heads/v8' -IncludePaths @('graphify/skill-codex.md', 'graphify/skills/codex/references')
        if (-not (Test-Path -LiteralPath (Join-Path $graphifyRoot 'graphify/skill-codex.md'))) {
            throw 'Skill Graphify (Codex) ausente no repositório publico.'
        }
        if (-not (Test-Path -LiteralPath (Join-Path $graphifyRoot 'graphify/skills/codex/references/query.md'))) {
            throw 'Referencias Graphify ausentes.'
        }
    }

    if (-not $SkipExtras) {
        foreach ($group in $extraGroups) {
            if (Test-NeedsGroup -Names $group.Names) {
                $includePaths = @($group.Names | ForEach-Object { Get-ExtraSkillRelativePath -Name $_ })
                $group.Root = Receive-PublicArchive -Label $group.Label -Url $group.Url -IncludePaths $includePaths
                foreach ($name in $group.Names) {
                    $src = Get-ExtraSkillPath -Root $group.Root -Name $name
                    if (-not (Test-Path -LiteralPath (Join-Path $src 'SKILL.md'))) { throw "Skill ausente: $name ($src)" }
                }
            }
        }
    }

    # Instala apenas apos validar todas as fontes remotas.
    if (-not $SkipMatt) {
        foreach ($name in $mattSkills) {
            if (-not $mattRoot) {
                Write-Host "[OK] Preservada: Matt/$name"
                $preserved += 1
                continue
            }
            $src = Join-Path $mattRoot "skills/engineering/$name"
            if (-not (Test-Path -LiteralPath $src)) { $src = Join-Path $mattRoot "skills/productivity/$name" }
            Install-SkillFolder -From $src -To (Join-Path $project ".agents/skills/$name") -Name "Matt/$name"
        }
    }
    if (-not $SkipECC) {
        foreach ($name in $eccSkills) {
            if (-not $eccRoot) {
                Write-Host "[OK] Preservada: ECC/$name"
                $preserved += 1
                continue
            }
            Install-SkillFolder -From (Join-Path $eccRoot "skills/$name") -To (Join-Path $project ".agents/skills/$name") -Name "ECC/$name"
        }
    }
    if (-not $SkipGraphify) {
        if (-not $graphifyRoot) {
            Write-Host '[OK] Graphify existente preservada.'
            $preserved += 1
        } else {
            $graphStage = Join-Path $temp 'graphify-prepared'
            New-Item -ItemType Directory -Path $graphStage -Force | Out-Null
            Copy-Item -LiteralPath (Join-Path $graphifyRoot 'graphify/skill-codex.md') -Destination (Join-Path $graphStage 'SKILL.md')
            Copy-Item -LiteralPath (Join-Path $graphifyRoot 'graphify/skills/codex/references') -Destination (Join-Path $graphStage 'references') -Recurse
            if ((Test-Path -LiteralPath $graphLegacy) -and (-not (Test-Path -LiteralPath $graphCurrent))) {
                Install-SkillFolder -From $graphStage -To $graphLegacy -Name 'Graphify (Codex legado)'
            } else {
                Install-SkillFolder -From $graphStage -To $graphCurrent -Name 'Graphify'
            }
        }
    }

    if (-not $SkipExtras) {
        foreach ($group in $extraGroups) {
            foreach ($name in $group.Names) {
                if (-not $group.Root) {
                    Write-Host "[OK] Preservada: $name"
                    $preserved += 1
                } else {
                    $src = Get-ExtraSkillPath -Root $group.Root -Name $name
                    Install-SkillFolder -From $src -To (Join-Path $project ".agents/skills/$name") -Name $name
                }
            }
        }
    }

    if (-not $NoAgentInstructions) {
        $agentPath = Join-Path $project 'AGENTS.md'
        $startMark = '<!-- UNIGRAN-SKILLS:BEGIN -->'
        $endMark = '<!-- UNIGRAN-SKILLS:END -->'
        $block = @'
<!-- UNIGRAN-SKILLS:BEGIN -->
## Skills UNIGRAN (instaladas de fontes publicas)

- Skills do projeto: `.agents/skills/`. Consulte apenas as relevantes para a tarefa.
- Use `unigran-router` quando disponivel para selecionar somente as skills relevantes; se nao estiver instalada, selecione manualmente. Para UI, dados, Auth, RD, infraestrutura e seguranca, consulte as skills UNIGRAN apropriadas. Informe skills usadas e testes realizados. Nao execute deploy, disparos ou alteracoes de producao sem autorizacao explicita.
- Primeiro uso do projeto: verifique a necessidade de invocar `setup-matt-pocock-skills` para configurar issues, triagem e documentacao; essa skill pede decisoes do usuario.
- Para planejar uma mudanca, `ask-matt` ajuda a escolher o fluxo; use `tdd`, `code-review` e `verification-loop` quando fizer sentido.
- Antes de alterar componentes sensiveis, considere `change-impact`, `security-review` e, para banco, `postgres-patterns`.
- Graphify: skill disponivel em `.agents/skills/graphify/` (ou `.codex/skills/graphify/` nos projetos legados). Sua CLI e seu grafo NAO sao instalados ou gerados automaticamente pelo bootstrap.
- Se `graphify-out/graph.json` existir e a CLI estiver disponivel, consulte o grafo para perguntas de arquitetura e atualize depois de alteracoes relevantes.
- Nao instale hooks, MCPs ou dependencias adicionais, nao altere codigo nem realize commits por causa deste bloco. Respeite o escopo da tarefa do usuario.
<!-- UNIGRAN-SKILLS:END -->
'@
        $utf8 = [System.Text.UTF8Encoding]::new($false)
        if (Test-Path -LiteralPath $agentPath) {
            $current = [IO.File]::ReadAllText($agentPath)
            $begin = $current.IndexOf($startMark)
            $end = if ($begin -ge 0) { $current.IndexOf($endMark, $begin) } else { -1 }
            if ($begin -ge 0 -and $end -ge 0) {
                $updated = $current.Substring(0, $begin) + $block + $current.Substring($end + $endMark.Length)
                Write-Host '[AGENTS.md] Bloco UNIGRAN atualizado; outras instrucoes preservadas.'
            } else {
                $updated = $current.TrimEnd() + "`r`n`r`n" + $block + "`r`n"
                Write-Host '[AGENTS.md] Bloco UNIGRAN adicionado.'
            }
        } else {
            $updated = $block + "`r`n"
            Write-Host '[AGENTS.md] Arquivo criado.'
        }
        [IO.File]::WriteAllText($agentPath, $updated, $utf8)
    }

    Write-Host "`nConcluido: $installed instaladas/atualizadas; $preserved existentes preservadas."
    Write-Host "Projeto: $project"
    Write-Host 'Abra uma nova sessao do Codex; veja o README do kit para o prompt inicial.'
    Write-Host 'Graphify CLI (opcional): uv tool install graphifyy'
}
finally {
    if (Test-Path -LiteralPath $temp) {
        try { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction Stop }
        catch { Write-Warning "Nao foi possivel limpar a pasta temporaria $temp. Detalhe: $($_.Exception.Message)" }
    }
}