import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["button", "checkbox", "textfield"];

  connect() {
    console.log("Factors controller connected!");
  }

  toggle() {
    // Find the #factorshelp div manually
    const helpSection = document.querySelector("#factorshelp");
    
    if (helpSection) {
      helpSection.style.display = helpSection.style.display === "none" ? "block" : "none";
    } else {
      console.error("Missing target: factorshelp");
    }
  }

  toggleAccordion(event) {
    event.preventDefault();
    const content = event.currentTarget.nextElementSibling;

    if (content) {
      content.style.display = content.style.display === "block" ? "none" : "block";
    }
  }

  updateTextField(event) {
    const checkbox = event.target; // The checkbox that was clicked
    const value = checkbox.value.split("_&&_")[1].trim(); // Extract factor name

    console.log("Checkbox clicked. Value:", value);
    console.log("Available text fields:", this.textfieldTargets);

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
}
