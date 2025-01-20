(function ($) {
  $.fn.CheckImg = function (uncheckedImg, checkedImg, path = '') {
    const ImgArray = [`${path}${uncheckedImg}`, `${path}${checkedImg}`];

    // Hide the original checkbox and add an image
    this.each(function () {
      const checkbox = $(this);
      checkbox.css({ display: 'none', visibility: 'hidden' });

      // Add the image
      const img = $('<img />').attr('src', ImgArray[checkbox.is(':checked') ? 1 : 0]);
      checkbox.after(img);

      // Copy title and alt attributes
      const copyAttr = (attr) => {
        const value = checkbox.attr(attr);
        if (value) img.attr(attr, value);
      };
      copyAttr('title');
      copyAttr('alt');

      // Handle image click
      img.on('click', function () {
        const isChecked = !checkbox.is(':checked');
        checkbox.prop('checked', isChecked);
        img.attr('src', ImgArray[isChecked ? 1 : 0]);
      });
    });

    return this;
  };
  
  document.addEventListener('DOMContentLoaded', () => {
    $('.custom-checkbox').CheckImg('unchecked.png', 'checked.png', '/images/');
  });
  
})(jQuery);