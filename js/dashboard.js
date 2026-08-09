$(document).ready(function () {
    // Menu Toggle Script
    $("#menu-toggle").click(function (e) {
        e.preventDefault();
        $("#wrapper").toggleClass("toggled");
    });

    // Initialize tooltips
    $('[data-toggle="tooltip"]').tooltip();

    // Sections Navigation
    const sections = {
        'Dashboard': '#dashboard-section',
        'Accounts': '#accounts-section',
        'Transfers': '#transfers-section',
        'Statements': '#statements-section',
        'Settings': '#settings-section'
    };

    $('.list-group-item-action').click(function (e) {
        // Exclude logout
        if ($(this).attr('href') !== '#' && !$(this).attr('href').startsWith('#')) return;

        e.preventDefault();

        const text = $(this).text().trim();
        const targetId = sections[text];

        if (targetId) {
            // Update active state
            $('.list-group-item-action').removeClass('active');
            $(this).addClass('active');

            // Show target section
            $('.content-section').hide();
            $(targetId).fadeIn();
        }
    });
