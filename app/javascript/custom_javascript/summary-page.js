
document.addEventListener('DOMContentLoaded', function() {
    // View Detail button functionality
    document.getElementById('btn_view_detail')?.addEventListener('click', function(e) {
      e.preventDefault();
      document.getElementById('view_detail').style.display = 'block';
      this.style.display = 'none';
      document.getElementById('btn_close_detail').style.display = 'block';
    });

    // Close Detail button functionality
    document.getElementById('btn_close_detail')?.addEventListener('click', function(e) {
      e.preventDefault();
      document.getElementById('view_detail').style.display = 'none';
      this.style.display = 'none';
      document.getElementById('btn_view_detail').style.display = 'block';
    });
});

function openPreviewModal() {
    const modal = document.getElementById("previewModal");
    const previewArea = document.getElementById("previewContent");
    const section = document.getElementById("content_yellow");

    if (section) {
      const clone = section.cloneNode(true); // clone the node with children
      previewArea.innerHTML = ""; // clear previous content
      previewArea.appendChild(clone); // append cloned styled node
      modal.style.display = "block";
    }
}

  function closePreviewModal() {
    document.getElementById("previewModal").style.display = "none";
  }

document.addEventListener('DOMContentLoaded', function() {
    // Get the email modal element
    const emailModal = document.getElementById('emaildialog');

    // Function to show the email modal
    function showEmailModal() {
      if (!emailModal) return;

      emailModal.style.display = 'block';

      // Add overlay effect to the page
      const overlay = document.createElement('div');
      overlay.className = 'modal-overlay';
      overlay.style.position = 'fixed';
      overlay.style.top = '0';
      overlay.style.left = '0';
      overlay.style.width = '100%';
      overlay.style.height = '100%';
      overlay.style.backgroundColor = 'rgba(0, 0, 0, 0.5)';
      overlay.style.zIndex = '1001';
      document.body.appendChild(overlay);

      // Position the modal in center
      emailModal.style.position = 'fixed';
      emailModal.style.zIndex = '1002';
      emailModal.style.left = '50%';
      emailModal.style.top = '50%';
      emailModal.style.transform = 'translate(-50%, -50%)';

      // Store reference to the overlay
      emailModal.overlay = overlay;
    }

    // Function to hide the email modal
    function hideEmailModal() {
      if (!emailModal) return;

      emailModal.style.display = 'none';

      // Remove the overlay
      if (emailModal.overlay) {
        document.body.removeChild(emailModal.overlay);
        emailModal.overlay = null;
      }
    }

    // Event listener for the close button
    document.addEventListener('click', function(e) {
      if (e.target && e.target.classList.contains('jqmClose')) {
        hideEmailModal();
      }
    });

    // Make the functions globally available
    window.showEmailModal = showEmailModal;
    window.hideEmailModal = hideEmailModal;

    // Add event listener to the "lnk_tip" button
    const emailButton = document.getElementById('lnk_tip');
    if (emailButton) {
      emailButton.addEventListener('click', function(e) {
        e.preventDefault();
        showEmailModal();
      });
    }

    // Handle form submission to prevent closing the modal if validation fails
    const emailForm = document.getElementById('new_lsd_emailer');
    if (emailForm) {
      emailForm.addEventListener('submit', function (e) {
        const emailTo = document.getElementById('emailto');
        const emailMsg = document.getElementById('fk_emailmsg');
        const hiddenEmailMsg = document.getElementById('emailmsg');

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
  });
