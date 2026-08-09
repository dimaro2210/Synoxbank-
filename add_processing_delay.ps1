# PowerShell script to add 7-second processing delay to transfer functions

$dashboardPath = "c:\Users\David\Desktop\Banking site\dashboard.html"
$content = Get-Content $dashboardPath -Raw -Encoding UTF8

# Update proceedInternalStep3 function
$oldInternalStep3 = @'
        window.proceedInternalStep3 = function () {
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
'@

$newInternalStep3 = @'
        window.proceedInternalStep3 = function () {
            const { name, account, amount, desc } = internalTransferData;

            // Show processing modal
            $('#processingModal').modal('show');

            // Process after 7 seconds
            setTimeout(function() {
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

                // Hide processing modal
                $('#processingModal').modal('hide');

                // Show step 3
                $('#internal-step-2').hide();
                $('#internal-step-3').show();
                $('#internal-step-indicator-2').removeClass('active').addClass('completed');
                $('#internal-step-indicator-3').addClass('active');

                save();
                window.scrollTo(0, 0);
            }, 7000); // 7 seconds delay
        };
'@

$content = $content.Replace($oldInternalStep3, $newInternalStep3)

# Update proceedIntlStep3 function
$oldIntlStep3 = @'
        window.proceedIntlStep3 = function () {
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
'@

$newIntlStep3 = @'
        window.proceedIntlStep3 = function () {
            const { name, amount, totalDebit } = intlTransferData;

            // Show processing modal
            $('#processingModal').modal('show');

            // Process after 7 seconds
            setTimeout(function() {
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

                // Hide processing modal
                $('#processingModal').modal('hide');

                // Show step 3
                $('#intl-step-2').hide();
                $('#intl-step-3').show();
                $('#intl-step-indicator-2').removeClass('active').addClass('completed');
                $('#intl-step-indicator-3').addClass('active');

                save();
                window.scrollTo(0, 0);
            }, 7000); // 7 seconds delay
        };
'@

$content = $content.Replace($oldIntlStep3, $newIntlStep3)

Write-Host "Added 7-second processing delay to both transfer functions!"

# Write back
$content | Out-File -FilePath $dashboardPath -Encoding UTF8 -NoNewline
