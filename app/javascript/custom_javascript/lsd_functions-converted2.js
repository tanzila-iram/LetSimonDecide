window.lval = { username: 'user', password: 'password', searchinput: 'search' };
window.flashfinished = true;
window.popupopen = false;
window.preload = [];
window.path2img = "/images/";
window.gidx = 0;
window.pass = 1;
window.animate_qtimeout = 10000;
window.loginbox_status = false;


window.browserInfo = (function () {
  const userAgent = navigator.userAgent.toLowerCase();

  const isSafari = /webkit/.test(userAgent) && !/chrome/.test(userAgent);
  const isOpera = /opera|opr/.test(userAgent);
  const isIE = /msie|trident/.test(userAgent);
  const isMozilla = /mozilla/.test(userAgent) && !/(compatible|webkit)/.test(userAgent);

  const browserVersionMatch = userAgent.match(/.+(?:rv|it|ra|ie|chrome|firefox|version|opr)[\/: ]([\d.]+)/) || [0, '0'];
  const version = browserVersionMatch[1];

  return {
    version,
    safari: isSafari,
    opera: isOpera,
    msie: isIE,
    mozilla: isMozilla,
  };
})();

window.animate_text = function (msg, i, msg2) {
  if (!popupopen || i === 1) {
    $('.animation_message').hide().html(msg).fadeIn('slow');
    switch (i) {
      case 2:
        setTimeout(() => window.animate_stage2(), 3000);
        break;
      case 1:
        setTimeout(() => {
          window.animate_text(`<div class='divhidden'><img src='/images/${lang}_decision_btn_normal.jpg' alt='button' />${msg2}</div>`, 2, msg2);
        }, 3000);
        break;
    }
  } else {
    setTimeout(() => window.animate_text(msg, i, msg2), 500);
  }
};

window.animate_stage2 = function () {
  $('.animation_message').hide();
  $('.animation_stage2').fadeIn('slow');
  $('#img_label_sm').css('left', parseInt($('#hpi_1').offset().left) + 10);
};

window.animate_questions = function (idx) {
  if (!popupopen || idx === 0) {
    if (questions[idx] !== '') {
      const divpt = questions[idx].length >= 55 ? '12px' : '23px';
      if (pass === 1) {
        $('#text_decision').hide().html(`<div style="background-color:#fff;">${questions[idx]}</div>`).css('padding-top', divpt);
        $('#text_decision_simon').hide().html(texts[idx]);
        if (idx === 5) {
          $('#text_decision_simon').css({ height: '113px', 'padding-top': '5px' });
        }
        $('#text_decision, #text_decision_simon').fadeIn('slow');
      }
    }
    if (flashfinished) {
      $('#home_video').html(`<img src='${path2img + aimages[idx]}' alt='image' />`);
    }
    gidx = idx;
    idx++;
    if (idx === questions.length) {
      pass++;
      idx = pass > 1 ? questions.length - 3 : 0;
      animate_qtimeout = pass > 1 ? 4000 : animate_qtimeout;
    }
  }
  setTimeout(() => window.animate_questions(idx), animate_qtimeout);
};


window.playhomevideo = function (msgplay, msgstop) {
  flashfinished = false;
  $('#video').flashembed({ src: 'video/video.swf', wmode: 'transparent' });
  $('#playvideo').hide();
  $('#stopvideo').fadeIn('slow');
};


window.stophomevideo = function (msgplay, msgstop) {
  flashfinished = true;
  $('#video').html(`<img src='${path2img + aimages[gidx]}' alt='image' />`);
  $('#stopvideo').hide();
  $('#playvideo').fadeIn('slow');
};

window.videofinishes = function () {
  flashfinished = true;
  $('#video_closebtn').html('CLOSE');
  $('#stopvideo').hide();
  $('#playvideo').fadeIn('slow');
};


window.preload_images = function () {
  for (let i = 0; i < aimages.length; i++) {
    preload[i] = document.createElement('img');
    preload[i].setAttribute('src', aimages[i]);
  }
};

window.animate_simonbubble = function (idx, time) {
  $('#simon_tooltip').html(`<div>${simonbubble[idx]}</div>`).slideDown();
  idx++;
  if (idx === simonbubble.length + 1) {
    idx = 0;
    $('#simon_tooltip').hide();
  } else {
    setTimeout(() => window.animate_simonbubble(idx, time), time);
  }
};

window.summary_simonbubble = function (percentaje, selectedtools) {
  if (percentaje >= 0 && percentaje < 1) {
    if (selectedtools === "chk_selectedtools_myscores,chk_selectedtools_mylifematch,chk_selectedtools_mypointsofview") {
      $('#simon_tooltip').html(`<div>${simonbubble[1]}</div>`).slideDown('slow');
    } else {
      $('#simon_tooltip').html(`<div>${simonbubble[0]}</div>`).slideDown('slow');
      $('#tietextfor_alltools').show();
    }
  } else if (percentaje >= 1 && percentaje <= 10) {
    $('#simon_tooltip').html(`<div>${simonbubble[2]}</div>`).slideDown('slow');
  } else if (percentaje > 10 && percentaje <= 30) {
    $('#simon_tooltip').html(`<div>${simonbubble[3]}</div>`).slideDown('slow');
  } else {
    $('#simon_tooltip').html(`<div>${simonbubble[4]}</div>`).slideDown('slow');
  }
};

window.toggle_simon_tooltip = function () {
  const simonTooltip = $("#simon_tooltip");
  if (simonTooltip.is(":visible")) {
    simonTooltip.fadeOut("slow");
  } else {
    simonTooltip.fadeIn("slow");
  }
};

// Globally accessible validate_frm_login
window.validate_frm_login = function () {
  let golgn = true;
  if ($("#username").val() === "") {
    $("#username").addClass("fld_alert");
    golgn = false;
  }
  if ($("#password").val() === "") {
    $("#password").addClass("fld_alert");
    golgn = false;
  }
  return golgn;
};

// Globally accessible position_bubble
window.position_bubble = function () {
  const icoleft = 20;
  const icopos = $("#simon_icon").offset();
  const left = parseInt(icopos.left) - parseInt($("#simon_tooltip").width()) - icoleft;
  $("#simon_tooltip").css({ left: `${left}px`, top: "8px" }).hide();
};

// Globally accessible toggle_loginbox
window.toggle_loginbox = function (cookie) {
  if (window.loginbox_status) {
    window.close_loginbox();
  } else {
    $("#loginbox").fadeIn("slow");
    window.loginbox_status = !window.loginbox_status;
    if (cookie === 1) {
      $("#password").focus();
    }
  }
};

// Globally accessible close_loginbox
window.close_loginbox = function () {
  $("#loginbox").fadeOut("slow");
  window.loginbox_status = !window.loginbox_status;
};


$(document).ready(function () {
  // Check if the browser is Internet Explorer using feature detection (replace $.browser)
  const isIE = !!document.documentMode;

  // Set password fields to text temporarily (if not IE)
  if (!isIE) {
    $("#password").each(function () {
      this.type = "text";
    });
  }

  // Attach focus and blur events to labeled fields
  $(".labeled")
    .on("focus", function () {
      const pos = $(this).attr("id");
      if (!isIE && pos === "password") this.type = "password";
      if (this.value === window.lval[pos]) this.value = "";
    })
    .on("blur", function () {
      const pos = $(this).attr("id");
      if (this.value === "") {
        this.value = window.lval[pos];
        if (!isIE && pos === "password") this.type = "text";
      }
    })
    .attr("autocomplete", "off");

  // Change button images on mouse events
  $("#decision_btn")
    .on("mousedown", function () {
      $(this).attr("src", `/images/${lang}/decision_btn_pressed.jpg`);
    })
    .on("mouseup", function () {
      $(this).attr("src", `/images/${lang}/decision_btn_normal.jpg`);
    })
    .on("mouseout", function () {
      $(this).attr("src", `/images/${lang}/decision_btn_normal.jpg`);
    });

  // Validate login form on button click
  $(".button_sigin_search").click(function () {
    return window.validate_frm_login();
  });

  // Adjust tooltip and login box positions for IE
  if (isIE) {
    const version = document.documentMode;
    if (version < 7) {
      $("#content_internal").css("visibility", "hidden");
      $("#sidebar").hide("fast");
      $("#browserError").jqm({ modal: true });
      $("#browserError").jqmShow();
    }

    $("#simon_tooltip").css("left", $("body").offset().left);
    $("#loginbox").css("left", $("body").offset().left);

    $(window).on("resize", function () {
      $("#simon_tooltip").css("left", $("body").offset().left);
      $("#loginbox").css("left", $("body").offset().left);
    });
  }

  // Logout functionality
  $("#signout").click(function () {
    $(this).attr("disabled", "disabled");
    $("#delete_lsd_session").trigger("submit");
  });

  // Facebook logout (if FB SDK is loaded)
  if (typeof FB !== "undefined") {
    $("#signout").click(function () {
      $(this).attr("disabled", "disabled");
      FB.Connect.logout(function () {
        window.location = "/lsd_sessions/destroy";
      });
      return false;
    });
    console.log("FB SDK initialized for LSD App.");
  } else {
    console.log("FB SDK not loaded.");
  }

  // Handle generic email modal
  let gemail_top = 1;

  // $("#generic_email").jqDrag(".jqDrag").jqm({
  //   overlay: 0,
  //   onShow: function (h) {
  //     // Set position based on clicked icon
  //     const hbpos = gemail_top === 1 ? $("#icon_gemail_top").offset() : $("#icon_gemail").offset();
  //     const css = hbpos.top > 1000
  //       ? { left: `${hbpos.left - 250}px`, top: `${hbpos.top - 58}px`, width: "250px" }
  //       : { left: `${hbpos.left - 250}px`, top: `${hbpos.top}px`, width: "250px" };

  //     $("#generic_email").css(css);
  //     h.w.slideDown();
  //   },
  //   onHide: function (h) {
  //     h.w.slideUp("slow", function () {
  //       if (h.o) h.o.remove();
  //     });
  //   }
  // });

  $("#generic_email").draggable({
    handle: ".jqDrag",
    containment: "window",
  });

  $("#generic_email").jqm({
    overlay: 0,
    onShow: function (h) {
      const hbpos =
        gemail_top === 1
          ? $("#icon_gemail_top").offset()
          : $("#icon_gemail").offset();

      const css =
        hbpos.top > 1000
          ? { left: `${hbpos.left - 250}px`, top: `${hbpos.top - 58}px`, width: "250px" }
          : { left: `${hbpos.left - 250}px`, top: `${hbpos.top}px`, width: "250px" };

      $("#generic_email").css(css);
      h.w.slideDown();
    },
    onHide: function (h) {
      h.w.slideUp("slow", function () {
        if (h.o) h.o.remove();
      });
    },
  });

  // Show generic email modal based on clicked icon



  $("#icon_gemail_top").click(function () {
    gemail_top = 1;
    if (!$("#generic_email").is(":visible")) {
      $("#generic_email").jqmShow();
    }
    return false;
  });

  $("#icon_gemail").click(function () {
    gemail_top = 0;
    if (!$("#generic_email").is(":visible")) {
      $("#generic_email").jqmShow();
    }
    return false;
  });

  // Initialize alert modal
  $("#alert_gemail").jqm({
    overlay: 70,
    modal: true,
    onShow: function (h) {
      h.w.fadeIn("normal");
    },
    onHide: function (h) {
      h.w.fadeOut("slow", function () {
        if (h.o) h.o.remove();
      });
    }
  });
});

window.validateWords = function (inputArray) {
  const restrictedWords = [
    "suicide", "kill", "slaughter", "murder", "drugs", "homicide", "rape", "violate",
    "molest", "alcohol", "arrest", "attack", "abuse", "crime", "beat", "slap", "drunk",
    "illegal", "violence", "jail", "steal", "rob", "burglary", "robbery", "theft", "vandalize"
  ];

  console.log("Input Array:", inputArray);

  if (!Array.isArray(inputArray)) {
    console.error("validateWords: Input is not an array");
    return false;
  }

  const isValid = inputArray.every(word =>
    !restrictedWords.includes(word.trim().toLowerCase())
  );

  console.log("Validation Result:", isValid ? "Valid Input" : "Restricted Words Found");
  return isValid;
};


window.playPopupVideo = function (videoSrc, msgPlay, msgStop) {
  const videoElement = document.getElementById('popup_video');

  if (!videoElement) {
    console.error("playPopupVideo: Video element with ID 'popup_video' not found.");
    return;
  }
  videoElement.src = videoSrc;
  videoElement.style.display = 'block';

  videoElement.play()
    .then(() => {
      if (msgPlay) console.log(msgPlay);
    })
    .catch(error => {
      console.error("Error playing video:", error);
    });

  videoElement.addEventListener('ended', () => {
    if (msgStop) console.log(msgStop);
    videoElement.style.display = 'none'; // Hide the video after playback
  });
};


window.lsdSwapImage = function (newImg, obj) {
  if (obj && obj.tagName === 'IMG') {
    obj.src = `images/${newImg}`;
  } else {
    console.error("lsdSwapImage: Provided object is not a valid image element.");
  }
};

window.sendgEmail = function (urlMailer, onerecipient, validemail, emailok) {
  const alertGEmail = document.getElementById("alert_gemail");
  if (!alertGEmail) {
    console.error("sendgEmail: Element with ID 'alert_gemail' not found.");
    return;
  }

  const okButton = alertGEmail.querySelector(".jqmClose");
  if (okButton) {
    okButton.remove();
  }

  const buttonContainer = document.createElement("div");
  buttonContainer.style.textAlign = "center";
  const okInput = document.createElement("input");
  okInput.type = "button";
  okInput.value = "OK";
  okInput.className = "jqmClose";
  buttonContainer.appendChild(okInput);
  alertGEmail.appendChild(buttonContainer);

  okInput.addEventListener('click', function(){
    $('#alert_gemail').hide();
  });
  const sendButton = document.getElementById("btn_gemail");
  if (sendButton) {
    sendButton.disabled = true;
  }

  const messageTextarea = document.querySelector("#new_lsd_generic_email textarea");
  if (messageTextarea) {
    messageTextarea.value = messageTextarea.value.trim();
  }

  const emailPattern = /^[a-z][a-z0-9._-]*@[a-z][a-z0-9._-]*(\.[a-z]+)+$/i;
  const emailTo = document.getElementById("gemail_to");
  if (emailTo && emailTo.value !== "") {
    const emailList = emailTo.value.split(/,\s*/).map(email => email.trim());
    for (const email of emailList) {
      if (!emailPattern.test(email)) {
        alert(validemail);
        if (sendButton) sendButton.disabled = false;
        return false;
      }
    }
    const tokenElement = document.querySelector("input[name='authenticity_token']");
    const data = {
      authenticity_token: tokenElement ? tokenElement.value : "",
      emailto: emailTo.value,
      message: document.getElementById("gemail_msg").value || "",
    };

    // Send the GET request
    fetch(urlMailer, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
      },
      body: JSON.stringify(data),
    })
      .then(response => response.text())
      .then(result => {
        const alertMessage = alertGEmail.querySelector("p");
        if (result === "1") {
          if (alertMessage) alertMessage.innerHTML = emailok;
          alertGEmail.style.display = "none"; // Hide the email modal
          // Clear form fields
          document.querySelectorAll("#new_lsd_generic_email input[type=text], textarea").forEach(field => {
            field.value = "";
          });      
        } else {
          if (alertMessage) alertMessage.innerHTML = "Error sending email";
        }
        alertGEmail.style.display = "block"; // Show alert
        if (sendButton) sendButton.disabled = false;
      })
      .catch(error => {
        console.error("Error sending email:", error);
        if (sendButton) sendButton.disabled = false;
      });
  } else {
    alert(onerecipient);
    if (sendButton) sendButton.disabled = false;
    return false;
  }
};

