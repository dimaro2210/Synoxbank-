# PowerShell script to update dashboard.html

# Read the dashboard file
$dashboardPath = "c:\Users\David\Desktop\Banking site\dashboard.html"
$transferSectionPath = "c:\Users\David\Desktop\Banking site\transfer_section_new.html"

$content = Get-Content $dashboardPath -Raw -Encoding UTF8
$newTransferSection = Get-Content $transferSectionPath -Raw -Encoding UTF8

# Find and replace the old transfer section
# We'll find the start and end markers
$startMarker = "<!-- TRANSFERS SECTION -->"
$endMarker = "<!-- INVESTMENTS SECTION"

$startIndex = $content.IndexOf($startMarker)
$endIndex = $content.IndexOf($endMarker)

if ($startIndex -ge 0 -and $endIndex -gt $startIndex) {
    # Extract the parts
    $beforeSection = $content.Substring(0, $startIndex)
    $afterSection = $content.Substring($endIndex)
    
    # Combine with new section
    $content = $beforeSection + $newTransferSection + "`r`n`r`n                " + $afterSection
    
    Write-Host "Transfer section replaced successfully!"
} else {
    Write-Host "Could not find transfer section markers!"
    exit 1
}

# Now add the JavaScript functions
$jsToInsert = @'

        // --- TRANSFER FLOW FUNCTIONS ---
        
        let internalTransferData = {};
        let intlTransferData = {};

        // Internal Transfer Functions
        window.proceedInternalStep2 = function() {
            const name = $('#internal-recipient-name').val().trim();
            const account = $('#internal-recipient-account').val().trim();
            const bank = $('#internal-recipient-bank').val().trim();
            const amount = parseFloat($('#internal-amount').val());
            const desc = $('#internal-description').val().trim() || 'No description';

            if (!name || !account || !bank || !amount || amount <= 0) {
                showToast('Please fill in all required fields', 'error');
                return;
            }

            if (amount > s.balance) {
                showToast('Insufficient funds', 'error');
                return;
            }

            // Store data
            internalTransferData = { name, account, bank, amount, desc };

            // Update summary
            $('#internal-summary-recipient').text(name);
            $('#internal-summary-account').text(account);
            $('#internal-summary-bank').text(bank);
            $('#internal-summary-desc').text(desc);
            $('#internal-summary-amount').text(formatUSD(amount));

            // Show step 2
            $('#internal-step-1').hide();
            $('#internal-step-2').show();
            $('#internal-step-indicator-1').removeClass('active').addClass('completed');
            $('#internal-step-indicator-2').addClass('active');
            window.scrollTo(0, 0);
        };

        window.backToInternalStep1 = function() {
            $('#internal-step-2').hide();
            $('#internal-step-1').show();
            $('#internal-step-indicator-2').removeClass('active');
            $('#internal-step-indicator-1').removeClass('completed').addClass('active');
        };

        window.proceedInternalStep3 = function() {
            const { name, account, amount, desc } = internalTransferData;

            // Deduct from balance
            s.balance -= amount;

            // Generate transaction ID
            const txid = 'TXN' + Date.now().toString().slice(-8);

            // Add to transaction history
            addTransaction('debit', amount, `Transfer to ${name} - ${desc}`, 'Just now');

            // Update success screen
            $('#internal-success-amount').text(formatUSD(amount));
            $('#internal-success-recipient').text(name);
            $('#internal-success-txid').text(txid);

            // Show step 3
            $('#internal-step-2').hide();
            $('#internal-step-3').show();
            $('#internal-step-indicator-2').removeClass('active').addClass('completed');
            $('#internal-step-indicator-3').addClass('active');

            save();
            window.scrollTo(0, 0);
        };

        window.resetInternalTransfer = function() {
            $('#internal-form-step1')[0].reset();
            $('#internal-step-3').hide();
            $('#internal-step-1').show();
            $('#internal-step-indicator-1').removeClass('completed').addClass('active');
            $('#internal-step-indicator-2').removeClass('completed active');
            $('#internal-step-indicator-3').removeClass('active');
            internalTransferData = {};
            window.scrollTo(0, 0);
        };

        // International Transfer Functions
        window.proceedIntlStep2 = function() {
            const name = $('#intl-recipient-name').val().trim();
            const country = $('#intl-recipient-country').val().trim();
            const swift = $('#intl-swift').val().trim();
            const iban = $('#intl-iban').val().trim();
            const bankName = $('#intl-bank-name').val().trim();
            const bankAddress = $('#intl-bank-address').val().trim();
            const amount = parseFloat($('#intl-amount').val());
            const purpose = $('#intl-purpose').val().trim();

            if (!name || !country || !swift || !iban || !bankName || !bankAddress || !amount || !purpose) {
                showToast('Please fill in all required fields', 'error');
                return;
            }

            if (amount < 100) {
                showToast('Minimum international transfer amount is $100', 'error');
                return;
            }

            const totalDebit = amount + 25; // Add $25 fee

            if (totalDebit > s.balance) {
                showToast('Insufficient funds (including $25 fee)', 'error');
                return;
            }

            // Store data
            intlTransferData = { name, country, swift, iban, bankName, bankAddress, amount, purpose, totalDebit };

            // Update summary
            $('#intl-summary-recipient').text(name);
            $('#intl-summary-country').text(country);
            $('#intl-summary-swift').text(swift);
            $('#intl-summary-iban').text(iban);
            $('#intl-summary-bank').text(bankName);
            $('#intl-summary-purpose').text(purpose);
            $('#intl-summary-amount').text(formatUSD(amount));
            $('#intl-summary-total').text(formatUSD(totalDebit));

            // Show step 2
            $('#intl-step-1').hide();
            $('#intl-step-2').show();
            $('#intl-step-indicator-1').removeClass('active').addClass('completed');
            $('#intl-step-indicator-2').addClass('active');
            window.scrollTo(0, 0);
        };

        window.backToIntlStep1 = function() {
            $('#intl-step-2').hide();
            $('#intl-step-1').show();
            $('#intl-step-indicator-2').removeClass('active');
            $('#intl-step-indicator-1').removeClass('completed').addClass('active');
        };

        window.proceedIntlStep3 = function() {
            const { name, amount, totalDebit } = intlTransferData;

            // Deduct from balance
            s.balance -= totalDebit;

            // Generate transaction ID
            const txid = 'INTL' + Date.now().toString().slice(-8);

            // Add to transaction history
            addTransaction('debit', totalDebit, `International Transfer to ${name} (incl. $25 fee)`, 'Just now');

            // Update success screen
            $('#intl-success-amount').text(formatUSD(amount));
            $('#intl-success-total').text(formatUSD(totalDebit));
            $('#intl-success-recipient').text(name);
            $('#intl-success-txid').text(txid);

            // Show step 3
            $('#intl-step-2').hide();
            $('#intl-step-3').show();
            $('#intl-step-indicator-2').removeClass('active').addClass('completed');
            $('#intl-step-indicator-3').addClass('active');

            save();
            window.scrollTo(0, 0);
        };

        window.resetIntlTransfer = function() {
            $('#intl-form-step1')[0].reset();
            $('#intl-step-3').hide();
            $('#intl-step-1').show();
            $('#intl-step-indicator-1').removeClass('completed').addClass('active');
            $('#intl-step-indicator-2').removeClass('completed active');
            $('#intl-step-indicator-3').removeClass('active');
            intlTransferData = {};
            window.scrollTo(0, 0);
        };

'@

# Insert the JavaScript before "// --- UI UTILS ---"
$jsMarker = "        // --- UI UTILS ---"
$content = $content.Replace($jsMarker, $jsToInsert + "`r`n" + $jsMarker)

# Write back to file
$content | Out-File -FilePath $dashboardPath -Encoding UTF8 -NoNewline

Write-Host "Dashboard updated successfully!"
Write-Host "- Replaced transfer section with new multi-step flow"
Write-Host "- Added JavaScript functions for transfer handling"
