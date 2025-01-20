// app/javascript/lsd_fconnect.js

document.addEventListener("DOMContentLoaded", function () {
  // Check if the Facebook SDK is loaded and the required elements are present
  const signoutButton = document.getElementById('signout');
  const deleteLsdSessionForm = document.getElementById('delete_lsd_session');

  if (typeof FB === 'undefined') {
      console.log('FB SDK not loaded.');
      return;
  }

  if (!signoutButton || !deleteLsdSessionForm) {
      console.log('Required elements not found. Skipping FB Connect initialization.');
      return;
  }

  console.log('FB SDK initialized for LSD App.');

  // Add event listener to the signout button
  signoutButton.addEventListener('click', function (event) {
      event.preventDefault();
      this.setAttribute('disabled', 'disabled');
      deleteLsdSessionForm.submit();

      FB.Connect.logout();
      return false;
  });
});
