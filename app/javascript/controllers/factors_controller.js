import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["button", "checkbox", "textfield"];

  connect() {
    console.log("Factors controller connected!");

    // Check checkboxes based on input field values
    this.checkCheckboxesBasedOnInputFields();
  }

  toggle() {
    // Find the #factorshelp div manually
    const helpSection = document.querySelector("#factorshelp");

    if (helpSection) {
      helpSection.style.display = helpSection.style.display === "none" ? "block" : "none";

      // Check checkboxes based on input field values when help section is toggled
      if (helpSection.style.display === "block") {
        this.checkCheckboxesBasedOnInputFields();
      }
    } else {
      console.error("Missing target: factorshelp");
    }
  }

  toggleAccordion(event) {
    event.preventDefault();
    const content = event.currentTarget.nextElementSibling;
    if (content) {
      const isVisible = content.style.height && content.style.height !== "0px";
      if (isVisible) {
        // Collapse Animation
        content.style.height = content.scrollHeight + "px"; // Set current height
        content.offsetHeight; // Force reflow
        content.style.transition = "height 0.3s ease-in-out, opacity 0.3s ease-in-out";
        content.style.opacity = "1"; // Ensure opacity starts from 1
        requestAnimationFrame(() => {
          content.style.height = "0px"; // Collapse smoothly
          content.style.opacity = "0"; // Fade out simultaneously
        });

        content.addEventListener(
          "transitionend",
          function hide(event) {
            if (event.propertyName === "height") {
              content.style.display = "none"; // Hide after animation
              content.style.height = "0px";
              content.style.transition = "";
              content.style.opacity = "0";
              content.removeEventListener("transitionend", hide);
            }
          }
        );
      } else {
        // Expand Animation
        content.style.display = "block"; // Show content first
        content.style.opacity = "0"; // Start from invisible
        content.style.height = "auto";
        content.offsetHeight; // Force reflow
        content.style.transition = "height 0.3s ease-in-out, opacity 0.3s ease-in-out";
        requestAnimationFrame(() => {
          content.style.height = content.scrollHeight + "px"; // Expand smoothly
          content.style.opacity = "1"; // Fade in simultaneously
        });

        content.addEventListener(
          "transitionend",
          function resetHeight(event) {
            if (event.propertyName === "height") {
              content.style.height = "auto"; // Allow dynamic height
              content.style.transition = "";
              content.removeEventListener("transitionend", resetHeight);
            }
          }
        );
      }
    }
  }

  updateTextField(event) {
    const checkbox = event.target; // The checkbox that was clicked
    const value = checkbox.value.split("_&&_")[1].trim(); // Extract factor name

    if (this.textfieldTargets.length === 0) {
      console.error("No text fields found! Check your HTML.");
      return;
    }

    if (checkbox.checked) {
      // Find the first empty text field and set its value
      for (let textField of this.textfieldTargets) {
        if (textField.value.trim() === "") {
          textField.value = value;

          // Ensure the row (tr) containing this text field is visible
          let row = textField.closest("tr");
          if (row) {
            row.style.display = "table-row";
          }

          return;
        }
      }
    } else {
      // If unchecked, remove its value from the text field
      for (let textField of this.textfieldTargets) {
        if (textField.value.trim() === value) {
          textField.value = "";

          // Hide the row again if the number of visible fields exceeds 5
          let row = textField.closest("tr");
          if (row && [...this.textfieldTargets].filter(tf => tf.value.trim() !== "").length > 5) {
            row.style.display = "none";
          }

          return;
        }
      }
    }
  }

  checkCheckboxesBasedOnInputFields() {
    this.textfieldTargets.forEach((textField) => {
      const textFieldValue = textField.value.trim().toLowerCase();

      this.checkboxTargets.forEach((checkbox) => {
        const checkboxValue = checkbox.value.split("_&&_")[1].trim().toLowerCase();

        if (textFieldValue === checkboxValue) {
          checkbox.checked = true;
        }
      });
    });
  }
}