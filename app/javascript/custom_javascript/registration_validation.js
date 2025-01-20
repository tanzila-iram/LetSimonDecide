// app/javascript/registration_validation.js

document.addEventListener("DOMContentLoaded", function () {
  const emailField = document.getElementById("login");
  const confirmEmailField = document.getElementById("login_confirm");
  const confirmEmailError = document.getElementById("login_confirm_error");

  const passwordField = document.getElementById("password1");
  const confirmPasswordField = document.getElementById("password_confirm");
  const confirmPasswordError = document.getElementById("password_confirm_error");

  const submitButton = document.getElementById("lsd_user_submit");

  // Ensure all required elements exist before proceeding
  if (!emailField || !confirmEmailField || !passwordField || !confirmPasswordField || !submitButton) {
    console.warn("Registration validation script skipped. Required elements are missing.");
    return;
  }

  function validateConfirmEmailField() {
    const emailValue = emailField.value.trim();
    const confirmEmailValue = confirmEmailField.value.trim();
    if (emailValue !== confirmEmailValue) {
      confirmEmailError.textContent = "Email addresses do not match.";
      confirmEmailError.style.display = "block";
    } else {
      confirmEmailError.style.display = "none";
    }
  }

  function validateConfirmPasswordField() {
    const passwordValue = passwordField.value.trim();
    const confirmPasswordValue = confirmPasswordField.value.trim();
    if (passwordValue !== confirmPasswordValue) {
      confirmPasswordError.textContent = "Passwords do not match.";
      confirmPasswordError.style.display = "block";
    } else {
      confirmPasswordError.style.display = "none";
    }
  }

  function validateForm() {
    const emailMatch = emailField.value === confirmEmailField.value;
    const passwordMatch = passwordField.value === confirmPasswordField.value;

    if (emailMatch && passwordMatch) {
      submitButton.disabled = false;
      submitButton.style.backgroundColor = "#4CAF50";
      submitButton.style.color = "#ffffff";
      submitButton.style.cursor = "pointer";
    } else {
      submitButton.disabled = true;
      submitButton.style.backgroundColor = "#cccccc";
      submitButton.style.color = "#666666";
      submitButton.style.cursor = "not-allowed";
    }
  }

  // Attach event listeners for validation
  emailField.addEventListener("input", validateConfirmEmailField);
  confirmEmailField.addEventListener("input", validateConfirmEmailField);
  passwordField.addEventListener("input", validateConfirmPasswordField);
  confirmPasswordField.addEventListener("input", validateConfirmPasswordField);

  emailField.addEventListener("keyup", validateForm);
  confirmEmailField.addEventListener("keyup", validateForm);
  passwordField.addEventListener("keyup", validateForm);
  confirmPasswordField.addEventListener("keyup", validateForm);

  // Initialize submit button state
  submitButton.disabled = true;
  submitButton.style.backgroundColor = "#cccccc";
  submitButton.style.color = "#666666";
  submitButton.style.cursor = "not-allowed";
});
