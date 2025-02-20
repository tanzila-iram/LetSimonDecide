document.addEventListener('DOMContentLoaded', function () {
    
      // Hide elements with class 'trhide'
      document.querySelectorAll('.trhide').forEach(function (el) {
          el.style.display = 'none';
      });

      // Initialize sliders
      document.querySelectorAll('.ui-slider').forEach(function (slider) {
          const idp = slider.id.split('-')[1];
          const handle = slider.querySelector('.ui-slider-handle');
          const radioButtons = document.querySelectorAll('.decstyle-' + idp);
          let slval = 0;

          // Determine initial slider value based on selected radio button
          radioButtons.forEach(function (radio) {
              if (radio.checked) {
                  switch (radio.value) {
                      case 'B': slval = 50; break;
                      case 'I': slval = 100; break;
                      default: slval = 0;
                  }
              }
          });

          // Set initial handle position
          const sliderWidth = slider.offsetWidth;
          const handleWidth = handle.offsetWidth;
          const maxPosition = sliderWidth - handleWidth;
          const initialPosition = (slval / 100) * maxPosition;
          handle.style.left = initialPosition + 'px';

          // Add event listeners for dragging the handle
          let isDragging = false;

          handle.addEventListener('mousedown', function (e) {
              isDragging = true;
              document.addEventListener('mousemove', onMouseMove);
              document.addEventListener('mouseup', onMouseUp);
          });

          function onMouseMove(e) {
              if (!isDragging) return;

              // Calculate new handle position
              const sliderRect = slider.getBoundingClientRect();
              let newPosition = e.clientX - sliderRect.left - (handleWidth / 2);

              // Constrain handle within slider bounds
              newPosition = Math.max(0, Math.min(maxPosition, newPosition));

              // Snap to the nearest of the three positions (0%, 50%, 100%)
              const snapThreshold = maxPosition / 2; // 50% of the slider width
              let snappedPosition;
              if (newPosition < snapThreshold / 2) {
                  snappedPosition = 0; // Position A
              } else if (newPosition < (snapThreshold * 1.5)) {
                  snappedPosition = maxPosition / 2; // Position B
              } else {
                  snappedPosition = maxPosition; // Position C
              }

              // Update handle position
              handle.style.left = snappedPosition + 'px';

              // Calculate slider value (0, 50, or 100)
              const value = Math.round((snappedPosition / maxPosition) * 100);
              let optval;
              switch (value) {
                  case 0: optval = 'A'; break;
                  case 50: optval = 'B'; break;
                  case 100: optval = 'I'; break;
              }

              // Update corresponding radio button
              document.querySelector('.decstyle-' + idp + '[value="' + optval + '"]').checked = true;
          }

          function onMouseUp() {
              isDragging = false;
              document.removeEventListener('mousemove', onMouseMove);
              document.removeEventListener('mouseup', onMouseUp);
          }

          // Handle clicks on slider track
          slider.addEventListener('click', function (e) {
              const sliderRect = slider.getBoundingClientRect();
              const clickPosition = e.clientX - sliderRect.left - (handleWidth / 2);

              // Snap to the nearest of the three positions (0%, 50%, 100%)
              const snapThreshold = maxPosition / 2; // 50% of the slider width
              let snappedPosition;
              if (clickPosition < snapThreshold / 2) {
                  snappedPosition = 0; // Position A
              } else if (clickPosition < (snapThreshold * 1.5)) {
                  snappedPosition = maxPosition / 2; // Position B
              } else {
                  snappedPosition = maxPosition; // Position C
              }

              // Update handle position
              handle.style.left = snappedPosition + 'px';

              // Calculate slider value (0, 50, or 100)
              const value = Math.round((snappedPosition / maxPosition) * 100);
              let optval;
              switch (value) {
                  case 0: optval = 'A'; break;
                  case 50: optval = 'B'; break;
                  case 100: optval = 'I'; break;
              }

              // Update corresponding radio button
              document.querySelector('.decstyle-' + idp + '[value="' + optval + '"]').checked = true;
          });
      });

      // Handle clicks on slider cells
      document.querySelectorAll('.tdslider').forEach(function (cell) {
          cell.addEventListener('click', function () {
              const classes = cell.className.split(' ');
              const vl = classes[2].split('_')[1];
              const sld = classes[1].split('_')[1];
              let slval = 0;

              switch (vl) {
                  case 'B': slval = 50; break;
                  case 'I': slval = 100; break;
                  case 'A': slval = 0; break;
              }

              const slider = document.getElementById('theslider-' + sld);
              const handle = slider.querySelector('.ui-slider-handle');
              const sliderWidth = slider.offsetWidth;
              const handleWidth = handle.offsetWidth;
              const maxPosition = sliderWidth - handleWidth;
              const newPosition = (slval / 100) * maxPosition;

              handle.style.left = newPosition + 'px';
              document.querySelector('.decstyle-' + sld + '[value="' + vl + '"]').checked = true;
          });
      });
  });
