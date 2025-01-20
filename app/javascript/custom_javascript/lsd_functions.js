// app/javascript/lsd_functions.js

const lval = { username: 'user', password: 'password', searchinput: 'search' };
let flashfinished = false;
const preload = [];
const path2img = "video/";

function animate_text(msg, i) {
    jQuery('.animation_message').hide().html(msg).fadeIn('slow');
    switch (i) {
        case 2:
            setTimeout(animate_stage2, 3000);
            break;
        case 1:
            setTimeout(() => {
                animate_text(
                    "<div class='divhidden'><img src='/images/decision_btn_normal.jpg' alt='button' />Now there is help</div>",
                    2
                );
            }, 2000);
            setTimeout(() => {
                jQuery('.animation_message img').css('visibility', 'visible').fadeIn();
            }, 3000);
            break;
    }
}

function animate_stage2() {
    jQuery('.animation_message').hide();
    jQuery('.animation_stage2').fadeIn('slow');
    animate_questions(0);
}

function animate_questions(idx) {
    jQuery('#text_decision').hide().html('<div style="background-color:#fff;">' + questions[idx] + '</div>').fadeIn('slow');
    if (flashfinished && idx !== questions.length - 1) {
        jQuery('#home_video').html("<img src='" + path2img + aimages[idx] + "' alt='image' />");
    }
    idx++;
    if (idx === questions.length) idx = 0;
    setTimeout(() => animate_questions(idx), 3000);
}

function videofinishes() {
    flashfinished = true;
}

function preload_images() {
    for (let i = 0; i < aimages.length; i++) {
        preload[i] = document.createElement('img');
        preload[i].setAttribute('src', path2img + aimages[i]);
    }
}

function setupFormInteractions() {
    // Adjust behavior for password fields (if necessary)
    const isIE = /MSIE|Trident/.test(window.navigator.userAgent);

    if (!isIE) {
        jQuery('#password').each(function () {
            this.type = 'text';
        });
    }

    jQuery('.labeled')
        .on('focus', function () {
            const pos = jQuery(this).attr('id');
            if (!isIE && pos === 'password') this.type = 'password';
            if (this.value === lval[pos]) this.value = '';
        })
        .on('blur', function () {
            const pos = jQuery(this).attr('id');
            if (this.value === '') {
                this.value = lval[pos];
                if (!isIE && pos === 'password') this.type = 'text';
            }
        });

    // Fix background image position
    const footer = jQuery('#footer');
    if (footer.length) {
        const foopos = footer.offset();
        const foonewtop = parseInt(foopos.top) + parseInt(footer.outerHeight()) - 602; // 602 is the height of the bg
        // jQuery('body').css('background-position', '0px ' + foonewtop + 'px');
    }
}

// Automatically execute functionality when the DOM is loaded
document.addEventListener("DOMContentLoaded", function () {
    // Check for specific elements to determine if the script should run
    const footer = jQuery('#footer');
    const labeledElements = jQuery('.labeled');
    const animationMessage = jQuery('.animation_message');

    if (footer.length || labeledElements.length || animationMessage.length) {
        setupFormInteractions();

        // If animation functionality is required
        if (animationMessage.length) {
            animate_text("Welcome to LSD", 1);
        }
    }
});
