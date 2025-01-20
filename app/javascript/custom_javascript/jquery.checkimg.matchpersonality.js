/**
 * jQuery Plugin: CheckImg Match Personality
 * Updated for Rails 8 with global initialization
 * Replaces checkboxes with images and manages "dominant" and "alternative" selections.
 */
(function ($) {
  $.fn.CheckImg = function (uncheckedImg, checkedImg, path = '', domTxt = '', altTxt = '') {
    const ImgArray = [`${path}${uncheckedImg}`, `${path}${checkedImg}`];

    this.each(function () {
      const checkbox = $(this);
      checkbox.css({ display: 'none', visibility: 'hidden' });

      // Create and insert an image element for the checkbox
      const img = $('<img />').attr('src', ImgArray[checkbox.is(':checked') ? 1 : 0]);
      checkbox.after(img);

      // Handle click events on the image
      img.on('click', function () {
        const isChecked = !checkbox.is(':checked');
        const value = checkbox.val();

        if (isChecked) {
          if (checkbox.hasClass('chdominant')) {
            // Uncheck all dominant checkboxes
            $('.chdominant').prop('checked', false).next().attr('src', ImgArray[0]);
            $('#dominant').val(value);

            // Prevent conflicts with alternative
            if ($('#alternative').val() === value && value !== '0') {
              $(`#alt_${value}`).prop('checked', false).next().attr('src', ImgArray[0]);
              $('#alternative').val('0');
              $('#alt_0').next().attr('src', ImgArray[1]);
              $('#check_alternative').html('');
            }

            // Update dominant check UI
            $('#check_dominant').html($('#alternativename_' + value).text() + ' ' + domTxt);
          } else if (checkbox.hasClass('chalternative')) {
            // Uncheck all alternative checkboxes
            $('.chalternative').prop('checked', false).next().attr('src', ImgArray[0]);
            $('#alternative').val(value);

            // Prevent conflicts with dominant
            if ($('#dominant').val() === value && value !== '0') {
              $(`#dom_${value}`).prop('checked', false).next().attr('src', ImgArray[0]);
              $('#dominant').val('0');
              $('#dom_0').next().attr('src', ImgArray[1]);
              $('#check_dominant').html('');
            }

            // Update alternative check UI
            $('#check_alternative').html($('#alternativename_' + value).text() + ' ' + altTxt);
          }
        } else {
          // Unselect checkbox logic
          if (checkbox.hasClass('chdominant')) {
            $('#dominant').val('0');
            $('#check_dominant').html('');
          } else {
            $('#alternative').val('0');
            $('#check_alternative').html('');
          }
        }

        // Update image and checkbox state
        img.attr('src', ImgArray[isChecked ? 1 : 0]);
        checkbox.prop('checked', isChecked);
      });
    });

    return this;
  };

  // Automatically initialize the plugin globally
  $(document).ready(function () {
    $('.chdominant, .chalternative').CheckImg(
      'unchecked.png',
      'checked.png',
      '/images/',
      'selected as dominant',
      'selected as alternative'
    );
  });
})(jQuery);
