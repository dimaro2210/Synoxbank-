# PowerShell script to fix all dashboard issues

$dashboardPath = "c:\Users\David\Desktop\Banking site\dashboard.html"
$content = Get-Content $dashboardPath -Raw -Encoding UTF8

# 1. Fix section title icon spacing - add margin-right to all section icons
$content = $content -replace '(\<i class="fa[sb] fa-[^"]+)("\s*style="color: #[^"]+;")', '$1 mr-3$2'
$content = $content -replace '(\<i class="fa[sb] fa-[^"]+) (text-[^"]+)"', '$1 $2 mr-3"'

# 2. Update balance to 3 million+
$content = $content -replace 'balance: 3500000\.00', 'balance: 3250000.00'

# 3. Fix Bitcoin card in investment to match dashboard overview style
$bitcoinCardOld = @'
                            <div class="glass-card bg-white p-4 h-100">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <h5 class="font-weight-bold mb-0"><i class="fab fa-bitcoin text-warning mr-2"></i>Bitcoin
                                    </h5>
'@

$bitcoinCardNew = @'
                            <div class="glass-card p-4 h-100" style="background: linear-gradient(135deg, #F7931A 0%, #C76E00 100%); color: white;">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <h5 class="font-weight-bold mb-0 text-white"><i class="fab fa-bitcoin mr-3"></i>Bitcoin
                                    </h5>
'@

$content = $content.Replace($bitcoinCardOld, $bitcoinCardNew)

# 4. Fix the Bitcoin balance display text color
$content = $content -replace '(\<h3 class="font-weight-bold mb-2" id="inv-btc-bal"\>)', '<h3 class="font-weight-bold mb-2 text-white" id="inv-btc-bal">'
$content = $content -replace '(\<p class="mb-0 opacity-75" id="inv-btc-price"\>)', '<p class="mb-0 text-white" style="opacity: 0.9;" id="inv-btc-price">'

Write-Host "Dashboard issues fixed!"
Write-Host "- Added spacing to section title icons"
Write-Host "- Updated balance to $3.25M"
Write-Host "- Fixed Bitcoin card styling"

# Write back
$content | Out-File -FilePath $dashboardPath -Encoding UTF8 -NoNewline
