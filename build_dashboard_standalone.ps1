# Build Combine Dashboard Single HTML File
# Converts all images to base64 data URIs and inlines all CSS/JS
# Uses localStorage instead of Supabase for authentication

$root = "C:\Users\David\Desktop\Banking site"
$dashboardPath = Join-Path $root "dashboard.html"
$outputPath = Join-Path $root "Dashboard_SingleFile.html"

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

Write-Host "Reading dashboard.html..."
$content = [System.IO.File]::ReadAllText($dashboardPath)

Write-Host "Inlining CSS..."
$content = [regex]::Replace($content, '<link rel="stylesheet" href="(css/[^"]+)">', {
    param($m)
    $cssPath = Join-Path $root $m.Groups[1].Value
    if (Test-Path $cssPath) {
        $cssContent = [System.IO.File]::ReadAllText($cssPath)
        return "<style>`n/* Inline $($m.Groups[1].Value) */`n$cssContent`n</style>"
    } else {
        Write-Warning "CSS not found: $cssPath"
        return $m.Groups[0].Value
    }
})

Write-Host "Inlining JS..."
$content = [regex]::Replace($content, '<script src="(js/[^"]+)"></script>', {
    param($m)
    $jsPath = Join-Path $root $m.Groups[1].Value
    if ($jsPath -match "supabase-config.js") {
        return ""
    }
    if (Test-Path $jsPath) {
        $jsContent = [System.IO.File]::ReadAllText($jsPath)
        return "<script>`n// Inline $($m.Groups[1].Value)`n$jsContent`n</script>"
    } else {
        Write-Warning "JS not found: $jsPath"
        return $m.Groups[0].Value
    }
})

# Remove Supabase script
$content = [regex]::Replace($content, '<script src="https://cdn\.jsdelivr\.net/npm/@supabase/supabase-js@2"></script>', "")
$content = [regex]::Replace($content, '<!-- Supabase JS SDK -->', "")
$content = [regex]::Replace($content, '<!-- Supabase Config -->', "")

Write-Host "Converting Images..."
$imagesToReplace = @(
    "images/LOGO-removebg-preview.png",
    "NEW PROFILE.jpeg",
    "images/US.png",
    "images/UK.png",
    "images/EU.png"
)

# Extract any images matched from HTML (src="images/...")
$imageMatches = [regex]::Matches($content, 'src="(images/[^"]+)"')
foreach ($m in $imageMatches) {
    if ($imagesToReplace -notcontains $m.Groups[1].Value) {
        $imagesToReplace += $m.Groups[1].Value
    }
}

foreach ($imgPath in $imagesToReplace) {
    $fullPath = Join-Path $root $imgPath
    if (Test-Path $fullPath) {
        $b64Uri = Get-DataUri $fullPath
        $content = $content.Replace($imgPath, $b64Uri)
        Write-Host "Encoded $imgPath"
    } else {
        Write-Warning "Image not found: $fullPath"
    }
}

Write-Host "Replacing Logic Engine..."
$localAuthJs = @"
// --- LOGIC ENGINE (LOCALSTORAGE) ---

        // Config & State
        const PRICES = { BTC: 98450.00 }; // Bitcoin only
        let txDisplayCount = 10; // Show more by default
        
        // Mock state initialization
        const defaultState = {
            balance: 142500.50,
            btc: 0.125,
            transactions: [
                {
                    type: 'credit',
                    amount: 5000,
                    desc: 'Incoming Transfer - Salary',
                    date: new Date(Date.now() - 86400000).toISOString() // 1 day ago
                },
                {
                    type: 'debit',
                    amount: 250,
                    desc: 'Amazon Purchase',
                    date: new Date(Date.now() - 172800000).toISOString() // 2 days ago
                },
                {
                    type: 'debit',
                    amount: 1200,
                    desc: 'Rent Payment',
                    date: new Date(Date.now() - 432000000).toISOString() // 5 days ago
                }
            ],
            profilePic: null,
            notifications: [
                {
                    title: 'Welcome to Synox',
                    message: 'Your account has been fully activated.',
                    date: new Date().toISOString(),
                    read: false
                }
            ],
            hasUnread: true,
            fullName: 'Lucas Rodriguez'
        };

        let s = JSON.parse(localStorage.getItem('synox_standalone_state'));
        if (!s) {
            s = defaultState;
            save();
        }

        // Initialize from LocalStorage
        `$(document).ready(async function () {
            // No session check required for standalone demo
            console.log('Using Standalone LocalStorage Demo');

            // Apply loaded data to UI
            updateUI();
            initUI();

            // Update BTC estimate on input
            `$('#buy-amount').on('input', updateBtcEstimate);

            // Update live prices periodically
            setInterval(simulateLivePrices, 3000);
        });

        // Save state
        function save() {
            localStorage.setItem('synox_standalone_state', JSON.stringify(s));
            updateUI();
        }

        // Transaction logging
        function addTransaction(type, amount, desc, dateStr = new Date().toISOString()) {
            s.transactions.unshift({ type, amount, desc, date: dateStr });
            if (s.transactions.length > 50) s.transactions.pop();
        }

        // Notification logging
        function addNotification(title, message) {
            s.notifications.unshift({
                title: title,
                message: message,
                date: new Date().toISOString(),
                read: false
            });
            s.hasUnread = true;
        }

"@

# PowerShell regex replace with Singleline mode (?s) to match across newlines
$content = [regex]::Replace($content, '(?s)// --- LOGIC ENGINE \(SUPABASE INTEGRATED\) ---.*?(?=\s*// --- UI UTILS ---)', $localAuthJs)

[System.IO.File]::WriteAllText($outputPath, $content, [System.Text.Encoding]::UTF8)

$fileSize = (Get-Item $outputPath).Length
Write-Host ""
Write-Host "=== DASHBOARD BUILD COMPLETE ==="
Write-Host "Output: $outputPath"
Write-Host "File size: $([math]::Round($fileSize / 1024, 2)) KB"
Write-Host ""
