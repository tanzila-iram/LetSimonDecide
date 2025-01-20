/**
 * CheckImg Plugin
 * Updated for automatic global initialization
 * Replaces checkboxes with images and manages their states.
 */
(function () {
  function CheckImg(selector, img0, img1, path = '') {
    const ImgArray = [`${path}${img0}`, `${path}${img1}`];

    const isChecked = (checkbox) => checkbox.checked;

    const addAttributes = (sourceElement, targetElement, attribute) => {
      const value = sourceElement.getAttribute(attribute);
      if (value !== null) {
        targetElement.setAttribute(attribute, value);
      }
    };

    // Core logic to handle each checkbox
    document.querySelectorAll(selector).forEach((checkbox) => {
      checkbox.style.display = 'none';
      checkbox.style.visibility = 'hidden';

      const img = document.createElement('img');
      img.src = ImgArray[isChecked(checkbox) ? 1 : 0];

      addAttributes(checkbox, img, 'title');
      addAttributes(checkbox, img, 'alt');

      checkbox.insertAdjacentElement('afterend', img);

      img.addEventListener('click', () => {
        const isNowChecked = !isChecked(checkbox);
        img.src = ImgArray[isNowChecked ? 1 : 0];
        checkbox.checked = isNowChecked;

        const activityList = document.getElementById('activitylist');
        if (activityList) {
          const nchecks = window.nchecks || [];
          const nacts = window.nacts || [];
          const maxSelections = 6;

          if (checkbox.checked) {
            if (nchecks.length + nacts.length >= maxSelections) {
              alert(window.txt_max_3_options || 'You can only select up to 3 options.');
              checkbox.checked = false;
              img.src = ImgArray[0];
            } else {
              const firstEmptyField = document.querySelector('.textfield_2[value=""]');
              if (firstEmptyField) {
                firstEmptyField.value = checkbox.value;
              }
              nchecks.push(checkbox.value);
            }
          } else {
            const index = nchecks.indexOf(checkbox.value);
            if (index > -1) {
              nchecks.splice(index, 1);
            }

            const textFields = document.querySelectorAll('.textfield_2');
            textFields.forEach((field) => {
              if (field.value.toLowerCase() === checkbox.value.toLowerCase()) {
                field.value = '';
              }
            });
          }
        }
      });
    });
  }

  // Automatically initialize the plugin globally
  document.addEventListener('DOMContentLoaded', () => {
    // Replace '.custom-checkbox' with the appropriate selector for your checkboxes
    CheckImg('.custom-checkbox', 'unchecked.png', 'checked.png', '/images/');
  });
})();
