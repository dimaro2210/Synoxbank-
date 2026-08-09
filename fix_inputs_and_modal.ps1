# PowerShell script to fix amount input styling and add processing animation

$dashboardPath = "c:\Users\David\Desktop\Banking site\dashboard.html"
$content = Get-Content $dashboardPath -Raw -Encoding UTF8

# Fix amount input styling - make it cleaner
$oldAmountInput = 'class="input-group-text bg-light border-0 font-weight-bold">$</span>'
$newAmountInput = 'class="input-group-text bg-transparent border-0 font-weight-bold" style="font-size: 1.1rem;">$</span>'
$content = $content.Replace($oldAmountInput, $newAmountInput)

$oldInputControl = 'class="form-control h-auto py-3 bg-light border-0"'
$newInputControl = 'class="form-control border-0 bg-transparent" style="padding: 0.75rem; font-size: 1rem;"'
$content = $content.Replace($oldInputControl, $newInputControl)

# Add background to input-group containers
$content = $content -replace '(<div class="input-group">)', '<div class="input-group" style="background: #f8f9fa; border-radius: 8px; overflow: hidden;">'

# Add processing modal HTML before closing body tag
$processingModal = @'

<!-- Processing Modal -->
<div class="modal fade" id="processingModal" data-backdrop="static" data-keyboard="false" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg" style="border-radius: 20px;">
            <div class="modal-body text-center py-5">
                <div class="spinner-border text-primary mb-4" role="status" style="width: 4rem; height: 4rem;">
                    <span class="sr-only">Processing...</span>
                </div>
                <h4 class="font-weight-bold mb-2">Processing Transfer</h4>
                <p class="text-muted mb-0">Please wait while we process your transaction...</p>
            </div>
        </div>
    </div>
</div>

</body>
'@

$content = $content.Replace('</body>', $processingModal)

Write-Host "Fixed amount input styling and added processing modal!"

# Write back
$content | Out-File -FilePath $dashboardPath -Encoding UTF8 -NoNewline
