# Build Combined Landing + Login Single HTML File
# Converts all images to base64 data URIs and inlines all CSS/JS
# Uses localStorage instead of Supabase for authentication

$root = "C:\Users\David\Desktop\Banking site"

# Function to convert file to base64 data URI
function Get-DataUri {
    param([string]$FilePath)
    if (-not (Test-Path $FilePath)) {
        Write-Warning "File not found: $FilePath"
        return ""
    }
    $ext = [System.IO.Path]::GetExtension($FilePath).ToLower()
    $mimeMap = @{
        '.png'  = 'image/png'; '.jpg' = 'image/jpeg'; '.jpeg' = 'image/jpeg'
        '.webp' = 'image/webp'; '.svg' = 'image/svg+xml'; '.gif' = 'image/gif'
    }
    $mime = $mimeMap[$ext]
    if (-not $mime) { $mime = 'application/octet-stream' }
    $bytes = [System.IO.File]::ReadAllBytes($FilePath)
    $b64 = [Convert]::ToBase64String($bytes)
    return "data:${mime};base64,$b64"
}

Write-Host "Starting build..."

# Build image data URI map
$imageMap = @{}
Get-ChildItem (Join-Path $root "images") -File | ForEach-Object {
    $key = "images/$($_.Name)"
    $imageMap[$key] = Get-DataUri $_.FullName
    Write-Host "  Encoded: $key"
}
$profilePath = Join-Path $root "NEW PROFILE.jpeg"
if (Test-Path $profilePath) {
    $imageMap["NEW PROFILE.jpeg"] = Get-DataUri $profilePath
    Write-Host "  Encoded: NEW PROFILE.jpeg"
}

# Helper: replace image references in text with data URIs
function Replace-ImageRefs {
    param([string]$content)
    foreach ($key in $imageMap.Keys) {
        $escaped = [regex]::Escape($key)
        $content = $content -replace $escaped, $imageMap[$key]
    }
    return $content
}

# Read and process CSS files
Write-Host "Reading CSS files..."
$cssFiles = @("bootstrap.min.css","animate.min.css","swiper-bundle.min.css","magnific-popup.min.css","odometer.min.css","style.css","header.css")
$allCssBlocks = New-Object System.Text.StringBuilder

foreach ($cssFile in $cssFiles) {
    $cssContent = [System.IO.File]::ReadAllText((Join-Path $root "css\$cssFile"))
    if ($cssFile -eq "style.css") {
        $cssContent = $cssContent -replace '@import url\("https://fonts\.googleapis\.com[^"]+"\);', ''
        $cssContent = Replace-ImageRefs $cssContent
    }
    [void]$allCssBlocks.AppendLine("/* === $cssFile === */")
    [void]$allCssBlocks.AppendLine($cssContent)
}

# Read JS files
Write-Host "Reading JS files..."
$jsFiles = @("jquery.min.js","bootstrap.min.js","bootstrap-dropdown-ml-hack.min.js","swiper-bundle.min.js","parallaxie.js","parallax-scroll.js","wow.min.js","magnific-popup.min.js","appear.min.js","odometer.min.js","ticker.min.js","main.js")
$allJsBlocks = New-Object System.Text.StringBuilder

foreach ($jsFile in $jsFiles) {
    $jsContent = [System.IO.File]::ReadAllText((Join-Path $root "js\$jsFile"))
    [void]$allJsBlocks.AppendLine("// === $jsFile ===")
    [void]$allJsBlocks.AppendLine($jsContent)
    [void]$allJsBlocks.AppendLine(";") # Safety semicolon between files
}

# Read localStorage auth script
$localAuthJs = [System.IO.File]::ReadAllText("C:\tmp\synox_local_auth.js")

# Read login form handler script
$loginFormJs = [System.IO.File]::ReadAllText("C:\tmp\synox_login_script.js")

# Read source HTML files
$indexHtml = [System.IO.File]::ReadAllText((Join-Path $root "index.html"))
$loginHtml = [System.IO.File]::ReadAllText((Join-Path $root "login.html"))

# Extract login page inline CSS
$loginCss = ""
$m = [regex]::Match($loginHtml, '(?s)<style>(.*?)</style>')
if ($m.Success) { $loginCss = Replace-ImageRefs $m.Groups[1].Value }

# Extract login body content (just the split-screen div, before scripts)
$loginBodyContent = ""
$m = [regex]::Match($loginHtml, '(?s)<body>\s*(.*?)\s*<!-- Scripts -->')
if ($m.Success) { $loginBodyContent = Replace-ImageRefs $m.Groups[1].Value.Trim() }

# Extract index.html body content
$indexBodyContent = ""
$m = [regex]::Match($indexHtml, '(?s)<body class="online_banking">(.*?)<!-- Framework - Jquery Include -->')
if ($m.Success) { $indexBodyContent = Replace-ImageRefs $m.Groups[1].Value.Trim() }

# Extract news script from index.html
$newsScript = ""
$m = [regex]::Match($indexHtml, '(?s)<!-- Live Financial News Script -->\s*<script>(.*?)</script>')
if ($m.Success) { $newsScript = $m.Groups[1].Value }

# Get logo data URI for favicon
$logoDataUri = $imageMap["images/LOGO-removebg-preview.png"]

Write-Host "Building combined HTML..."

# Build the HTML using StringBuilder to avoid PowerShell string issues
$html = New-Object System.Text.StringBuilder
[void]$html.AppendLine('<!DOCTYPE html>')
[void]$html.AppendLine('<html lang="en">')
[void]$html.AppendLine('<head>')
[void]$html.AppendLine('    <meta charset="utf-8">')
[void]$html.AppendLine('    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">')
[void]$html.AppendLine('    <meta http-equiv="x-ua-compatible" content="ie=edge">')
[void]$html.AppendLine('    <meta name="description" content="Synox International Banking">')
[void]$html.AppendLine('    <meta name="keywords" content="International Banking, Wealth Management, Private Banking, Investment Services">')
[void]$html.AppendLine('    <meta name="author" content="Synox International Banking">')
[void]$html.AppendLine('    <title>Synox International Banking - Premier International Banking</title>')
[void]$html.AppendLine("    <link rel=`"shortcut icon`" href=`"$logoDataUri`" type=`"image/png`">")
[void]$html.AppendLine("    <link rel=`"icon`" href=`"$logoDataUri`" type=`"image/png`">")
[void]$html.AppendLine('    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,100..1000;1,9..40,100..1000&display=swap">')
[void]$html.AppendLine('    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700&family=Montserrat:wght@300;400;500;600&display=swap" rel="stylesheet">')
[void]$html.AppendLine('    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">')

# Add all CSS
[void]$html.AppendLine('    <style>')
[void]$html.Append($allCssBlocks.ToString())
[void]$html.AppendLine('    </style>')

# Add login CSS
[void]$html.AppendLine('    <style>')
[void]$html.AppendLine($loginCss)
[void]$html.AppendLine('')
[void]$html.AppendLine('/* === Page Navigation Styles === */')
[void]$html.AppendLine('#landing-page { display: block; }')
[void]$html.AppendLine('#login-page { display: none; }')
[void]$html.AppendLine('body.show-login #landing-page { display: none; }')
[void]$html.AppendLine('body.show-login #login-page { display: block; }')
[void]$html.AppendLine('body.show-login { overflow: hidden; }')
[void]$html.AppendLine('.success-message { color: #28a745 !important; }')
[void]$html.AppendLine('.success-message.show { display: block; }')
[void]$html.AppendLine('    </style>')

[void]$html.AppendLine('</head>')
[void]$html.AppendLine('<body class="online_banking">')

# Landing page content
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- ==================== LANDING PAGE ==================== -->')
[void]$html.AppendLine('<div id="landing-page">')
[void]$html.AppendLine($indexBodyContent)
[void]$html.AppendLine('</div>')

# Login page content
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- ==================== LOGIN PAGE ==================== -->')
[void]$html.AppendLine('<div id="login-page">')
[void]$html.AppendLine($loginBodyContent)
[void]$html.AppendLine('</div>')

# All JS
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- ==================== ALL JAVASCRIPT ==================== -->')
[void]$html.AppendLine('<script>')
[void]$html.Append($allJsBlocks.ToString())
[void]$html.AppendLine('</script>')

# LocalStorage Auth (replaces Supabase)
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- LocalStorage Auth (replaces Supabase) -->')
[void]$html.AppendLine('<script>')
[void]$html.AppendLine($localAuthJs)
[void]$html.AppendLine('</script>')

# Page navigation script
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- Page Navigation -->')
[void]$html.AppendLine('<script>')
[void]$html.AppendLine('(function() {')
[void]$html.AppendLine('    function showLogin() {')
[void]$html.AppendLine('        document.body.classList.add("show-login");')
[void]$html.AppendLine('        window.scrollTo(0, 0);')
[void]$html.AppendLine('    }')
[void]$html.AppendLine('    function showLanding() {')
[void]$html.AppendLine('        document.body.classList.remove("show-login");')
[void]$html.AppendLine('        window.scrollTo(0, 0);')
[void]$html.AppendLine('    }')
[void]$html.AppendLine('    document.addEventListener("click", function(e) {')
[void]$html.AppendLine('        var link = e.target.closest("a");')
[void]$html.AppendLine('        if (link) {')
[void]$html.AppendLine('            var href = link.getAttribute("href");')
[void]$html.AppendLine('            if (href === "login.html") { e.preventDefault(); showLogin(); }')
[void]$html.AppendLine('            else if (href === "index.html") { e.preventDefault(); showLanding(); }')
[void]$html.AppendLine('        }')
[void]$html.AppendLine('    });')
[void]$html.AppendLine('    window.addEventListener("popstate", function() {')
[void]$html.AppendLine('        if (document.body.classList.contains("show-login")) showLanding();')
[void]$html.AppendLine('    });')
[void]$html.AppendLine('    window.showLogin = showLogin;')
[void]$html.AppendLine('    window.showLanding = showLanding;')
[void]$html.AppendLine('})();')
[void]$html.AppendLine('</script>')

# Login form handler script
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- Login Form Handler -->')
[void]$html.AppendLine('<script>')
[void]$html.AppendLine($loginFormJs)
[void]$html.AppendLine('</script>')

# News script
[void]$html.AppendLine('')
[void]$html.AppendLine('<!-- Live Financial News -->')
[void]$html.AppendLine('<script>')
[void]$html.AppendLine($newsScript)
[void]$html.AppendLine('</script>')

[void]$html.AppendLine('')
[void]$html.AppendLine('</body>')
[void]$html.AppendLine('</html>')

# Write the combined file
$outputPath = Join-Path $root "SynoxBanking_Combined.html"
[System.IO.File]::WriteAllText($outputPath, $html.ToString(), [System.Text.Encoding]::UTF8)

$fileSize = (Get-Item $outputPath).Length
Write-Host ""
Write-Host "=== BUILD COMPLETE ==="
Write-Host "Output: $outputPath"
Write-Host "File size: $([math]::Round($fileSize / 1024 / 1024, 2)) MB"
Write-Host ""
Write-Host "Contains:"
Write-Host "  - Landing page (all sections)"
Write-Host "  - Login page with full login + OTP process"
Write-Host "  - All images as base64 data URIs"
Write-Host "  - All CSS/JS inlined"
Write-Host "  - localStorage auth (NO Supabase)"
Write-Host ""
Write-Host "Demo credentials:"
Write-Host "  Email: david@synoxbank.com  |  Password: David2024!"
Write-Host "  Email: admin@synoxbank.com  |  Password: Admin2024!"
