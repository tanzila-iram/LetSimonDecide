document.addEventListener("DOMContentLoaded", function () {
  
  var curpos = 0;

  function hideElement(selector) {
    var el = document.querySelector(selector);
    if (el) el.style.display = "none";
  }

  function showElement(selector) {
    var el = document.querySelector(selector);
    if (el) el.style.display = "block";
  }

  function preloadImages() {
    var images = [
      "<%= @images_lang %>/button-get-your-answer-hover.gif",
      "<%= @images_lang %>/button-let-simon-help-hover.gif",
      "<%= @images_lang %>/button_decision_hover.gif",
      "<%= @images_lang %>/button-state-your-dilema-hover.gif",
      "simon-home2.jpg",
      "simon-home2.jpg"
    ];
    images.forEach(src => {
      var img = new Image();
      img.src = src;
    });
  }

  // Hide elements initially
  hideElement("#animation_home_left");
  hideElement("#animation_home_right1");

  preloadImages();

  var firstSlider = document.querySelector('#lnksl_1 img');
  if (firstSlider) {
    var itemOffset = firstSlider.getBoundingClientRect();
    var movetox = (itemOffset.left + 104) + "px";
    var movetoy = (itemOffset.top + 12) + "px";
    var hpslider = document.getElementById("hpslider");
    if (hpslider) {
      hpslider.style.top = movetoy;
      hpslider.style.left = movetox;
      hpslider.style.display = "block";
    }
  }

  document.querySelectorAll('.hpi_slider').forEach(slider => {
    slider.addEventListener('click', function (event) {
      event.preventDefault();
      var pos = parseInt(this.id.split('_')[1]); // Get the button position (1, 2, 3, etc.)
      if (pos !== curpos) {
        console.log("Clicked button position:", pos); // Debugging
        var itemOffset = this.querySelector('img').getBoundingClientRect();
        var movetox = (itemOffset.left + 104) + "px";
        var movetoy = itemOffset.top;
        var bgposx = ((pos - 1) * 50) + '%';

        if (hpslider) {
          hpslider.style.transition = "top 0.3s, left 0.3s";
          hpslider.style.top = (movetoy + 12) + "px";
          hpslider.style.left = movetox;
          hpslider.style.backgroundPosition = bgposx;
          setTimeout(() => hpslider.style.top = (movetoy - 12) + "px", 300);
        }

        if (pos !== 4) {
          hideElement("#iphone_app");
          showElement("#animation_home_left");
          showElement("#animation_home_right1");

          function showImage(imageNumber) {
            // Hide all images
            document.querySelectorAll("#animation_container img").forEach(img => img.style.display = "none");

            // Show the selected image
            var selectedImage = document.getElementById("animation_image_" + imageNumber);
            if (selectedImage) {
              selectedImage.style.display = "block";
            }
          }

          // Use the `pos` value from the slider's id to show the corresponding image
          showImage(pos); // Show the corresponding image

          var rightTitle = document.querySelector("#animation_home_right1 h2");
          var rightText = document.querySelector("#animation_home_right1 h3");

          if (rightTitle && rightText) {
            // Ensure pos is within the bounds of the arrays
            if (pos - 1 >= 0 && pos - 1 < hpi_slider_titles.length) {
              rightTitle.style.display = "none";
              rightTitle.innerHTML = hpi_slider_titles[pos - 1];
              setTimeout(() => rightTitle.style.display = "block", 300);
            } else {
              console.error("Invalid title index:", pos - 1); // Debugging
            }

            if (pos - 1 >= 0 && pos - 1 < hpi_slider_texts.length) {
              rightText.style.display = "none";
              rightText.innerHTML = hpi_slider_texts[pos - 1];
              setTimeout(() => rightText.style.display = "block", 300);
            } else {
              console.error("Invalid text index:", pos - 1); // Debugging
            }
          }
        }
        curpos = pos;
      }
    });
  });

  function updateDecisionButton(event, state) {
    var decisionBtn = document.getElementById("decision_btn_h");
    if (decisionBtn) {
      decisionBtn.src = `/images/<%= @images_lang %>/decision_btn_${state}.jpg`;
    }
  }

  var decisionTriggers = document.querySelectorAll("#decision_btn_h, #img_decison_trigger");
  decisionTriggers.forEach(trigger => {
    trigger.addEventListener("mousedown", () => updateDecisionButton(event, "pressed"));
    trigger.addEventListener("mouseup", () => updateDecisionButton(event, "normal"));
    trigger.addEventListener("mouseout", () => updateDecisionButton(event, "normal"));
  });
});
