document.addEventListener('DOMContentLoaded', function() {
    var emailClosed = true;
    var dialog = document.getElementById('emaildialog_recommend');
    var link = document.getElementById('lnk_recommend');
    // var emailInput = document.getElementById('emailto_recommend');
    // var emailMessageArea = document.getElementById('fk_emailmsg_recommend');
    // var sendButton = document.getElementById('btn_sendrecommend');
    var recommendForm = document.getElementById('new_lsd_emailer_recommend')

    // Show/hide dialog when the link is clicked
    link.addEventListener('click', function(event) {
      event.preventDefault();
      if (emailClosed) {
        var tbpos = link.getBoundingClientRect();
        dialog.style.left = (tbpos.left + window.scrollX + 25) + 'px';
        dialog.style.top = (tbpos.top + window.scrollY - 280) + 'px';
        dialog.style.display = 'block';
        emailInput.focus();
        emailClosed = false;
      } else {
        dialog.style.display = 'none';
        emailClosed = true;
      }
    });

    // Method 1: Use event delegation for the close icon
    document.addEventListener('click', function(event) {
      if (event.target && (
          event.target.id === 'jqmClose' ||
          event.target.className === 'jqmClose' ||
          event.target.classList.contains('jqmClose')
      )) {
        dialog.style.display = 'none';
        emailClosed = true;
      }
    });

    // Method 2: Try multiple selectors to find the close icon
    var closeSelectors = ['#jqmClose', '.jqmClose', 'img.jqmClose', '#emaildialog_recommend .jqmClose'];

    closeSelectors.forEach(function(selector) {
      var closeElements = document.querySelectorAll(selector);
      closeElements.forEach(function(element) {
        element.addEventListener('click', function() {
          dialog.style.display = 'none';
          emailClosed = true;
        });
      });
    });

    // // Handle Send button click with validation
    // if (sendButton) {
    //   sendButton.addEventListener('click', function(event) {
    //     event.preventDefault(); // Prevent form submission

    //     if (emailInput.value.trim() === '' || emailMessageArea.value.trim() === '') {
    //       // Show alert if either field is empty
    //       alert('Please add email address and message before sending.');
    //       return false; // Stop execution here if validation fails
    //     }

    //     document.getElementById('emailmsg_recommend').value = emailMessageArea.value;

    //     dialog.style.display = 'none';
    //     emailClosed = true;


    //     setTimeout(function() {
    //       alert('Email sent successfully');
    //     }, 10); // Small timeout to ensure dialog closes first visually
    //   });
    // }

     if (recommendForm) {
      recommendForm.addEventListener('submit', function (e) {
        const emailTo = document.getElementById('emailto_recommend');
        const emailMsg = document.getElementById('fk_emailmsg_recommend');
        const hiddenEmailMsg = document.getElementById('emailmsg_recommend');

        if (emailTo) {
          const inputValue = emailTo.value.trim();

          // Reject if space used as separator
          if (/\s/.test(inputValue) && !/,/.test(inputValue)) {
            emailTo.style.border = '1px solid red';
            alert("Please separate multiple email addresses using commas.");
            e.preventDefault();
            return;
          }

          // Split strictly on commas
          const emails = inputValue.split(",").map(e => e.trim()).filter(Boolean);
          const invalidEmails = emails.filter(email => !validateEmail(email));

          if (emails.length === 0 || invalidEmails.length > 0) {
            emailTo.style.border = '1px solid red';
            alert("Please enter only valid email address(es), separated by commas.");
            e.preventDefault();
            return;
          }

          emailTo.style.border = '';
        }

        // Copy message to hidden input
        if (emailMsg && hiddenEmailMsg) {
          hiddenEmailMsg.value = emailMsg.value.trim();
        }
      });
    }

    function validateEmail(email) {
      const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      return re.test(email.toLowerCase());
    }

    // Draggable functionality
    var isDragging = false;
    var offset = { x: 0, y: 0 };
    var dragHeader = dialog.querySelector('.jqDrag');
    if (dragHeader) {
      dragHeader.addEventListener('mousedown', function(e) {
        isDragging = true;
        offset.x = e.clientX - dialog.getBoundingClientRect().left;
        offset.y = e.clientY - dialog.getBoundingClientRect().top;
      });

      document.addEventListener('mousemove', function(e) {
        if (isDragging) {
          dialog.style.left = (e.clientX - offset.x) + 'px';
          dialog.style.top = (e.clientY - offset.y) + 'px';
        }
      });

      document.addEventListener('mouseup', function() {
        isDragging = false;
      });
    }

    // Close modal if user clicks outside of it
    document.addEventListener('click', function(event) {
      if (!dialog.contains(event.target) && !link.contains(event.target) && !emailClosed) {
        dialog.style.display = 'none';
        emailClosed = true;
      }
    });
  });

  ///////////////////// your thoughts js
  document.addEventListener("DOMContentLoaded", function () {
    var quesclosed = true;
    var questDialog = document.getElementById("questdialog");
    var questButton = document.getElementById("lnk_quest");
    var closeQuestDialog = questDialog ? questDialog.querySelector(".jqmClose") : null;
    var errorExplanation = document.getElementById("errorExplanation");

    function showQuestDialog() {
      var hbpos = questButton.getBoundingClientRect();
      questDialog.style.left = `${hbpos.left - 250}px`;
      questDialog.style.top = `${hbpos.top - 58}px`;
      questDialog.style.position = "fixed"; // Use fixed positioning
      questDialog.style.width = "250px";
      questDialog.style.display = "block";
      questDialog.style.opacity = "0";
      questDialog.style.transition = "opacity 0.5s ease-in";

      setTimeout(() => {
        questDialog.style.opacity = "1";
      }, 10);

      quesclosed = false;
    }

    function hideQuestDialog() {
      if (questDialog) {
        questDialog.style.opacity = "0";
        setTimeout(() => {
          questDialog.style.display = "none";
        }, 500);
        quesclosed = true;
      }
    }

    // Show modal on button click
    if (questButton && questDialog) {
      questButton.addEventListener("click", function (event) {
        event.preventDefault();
        quesclosed ? showQuestDialog() : hideQuestDialog();
      });
    }

    // Close modal when clicking close button
    if (closeQuestDialog) {
      closeQuestDialog.addEventListener("click", function () {
        hideQuestDialog();
      });
    }

    // Function to send questionnaire
    function sendQuest() {
      var btnSend = document.getElementById("btn_sendquestionaire");
      var questP1 = document.getElementById("quest_p1");

      if (!btnSend || !questP1) return;

      btnSend.disabled = true;

      if (questP1.value.trim() === "") {
        alert(alertMessage);
        btnSend.disabled = false;
        return false;
      } else {
        fetch("/lsd_emailer/sendquestionnaire/new", {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            "X-CSRF-Token": document.querySelector("input[name='authenticity_token']").value
          },
          body: JSON.stringify({ q1: questP1.value })
        })
        .then(response => response.text())
        .then(data => {
          btnSend.disabled = false;

          if (data === "1") {
            // Clear the input field
            questP1.value = "";

            // Show success message
            if (errorExplanation) {
              // alert('Email sent successfully');
              errorExplanation.innerHTML = successMessage
              errorExplanation.style.display = "block";
            }

            // First hide the message after 2 seconds
            setTimeout(() => {
              if (errorExplanation) {
                errorExplanation.style.display = "none";
              }
              // Then explicitly close the dialog
              hideQuestDialog();
            }, 3000);
          } else {
            if (errorExplanation) {
              // alert('Email sent successfully');
              errorExplanation.innerHTML = successMessage
              errorExplanation.style.display = "block";

              // Hide error message after 2 seconds
              setTimeout(() => {
                errorExplanation.style.display = "none";
                hideQuestDialog();
              }, 3000);
            }
          }
        })
        .catch(error => {
          console.error("Error:", error);
          btnSend.disabled = false;
        });
      }
    }

    // Assign sendQuest function to button click
    var sendButton = document.getElementById("btn_sendquestionaire");
    if (sendButton) {
      sendButton.addEventListener("click", function(e) {
        e.preventDefault();
        sendQuest();
      });
    }
  });
