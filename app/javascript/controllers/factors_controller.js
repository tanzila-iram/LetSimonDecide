import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["button", "checkbox", "textfield"];
  static values = {
    maxFactors: { type: Number, default: 15 }
  }

  connect() {
    console.log("Factors controller connected!");
    this.checkCheckboxesBasedOnInputFields();
    this.updateAddMoreButtonVisibility();
    
    // Add event listeners for manual input checking
    this.textfieldTargets.forEach(textField => {
      textField.addEventListener('change', this.checkManualDuplicateEntry.bind(this));
    });
  }

  // Check total number of non-empty factors
  countNonEmptyFactors() {
    return this.textfieldTargets.filter(
      field => field.value.trim() !== ''
    ).length;
  }

  // Check if a factor is already in the input fields
  isDuplicateFactor(factorName) {
    // Count how many times this factor appears in input fields
    const matchingFactors = this.textfieldTargets.filter(
      field => field.value.trim().toLowerCase() === factorName.trim().toLowerCase()
    );
    return matchingFactors.length > 1;
  }

  // Check for manual duplicate entry
  checkManualDuplicateEntry(event) {
    const currentField = event.target;
    const currentValue = currentField.value.trim().toLowerCase();

    // If value is empty, ignore
    if (currentValue === '') return;

    // Find other fields with the same value
    const matchingFields = this.textfieldTargets.filter(
      field => field !== currentField && 
               field.value.trim().toLowerCase() === currentValue
    );

    if (matchingFields.length > 0) {
      // Show alert for duplicate
      alert('This factor is already in the list');
      
      // Clear the current field
      currentField.value = '';

      // Uncheck corresponding checkbox if exists
      this.checkboxTargets.forEach(checkbox => {
        const [, factorName] = checkbox.value.split('_&&_');
        if (factorName.trim().toLowerCase() === currentValue) {
          checkbox.checked = false;
        }
      });
    }

    // Update add more button visibility
    this.updateAddMoreButtonVisibility();
  }

  // Update visibility of "Add More" button
  updateAddMoreButtonVisibility() {
    const addMoreButton = document.getElementById('btn_addmore');
    if (addMoreButton) {
      addMoreButton.style.display = 
        this.countNonEmptyFactors() >= this.maxFactorsValue 
          ? 'none' 
          : 'block';
    }
  }

  updateTextField(event) {
    const checkbox = event.target;
    const [factorId, factorName] = checkbox.value.split('_&&_');
    const currentFactorsCount = this.countNonEmptyFactors();
    const trimmedFactorName = factorName.trim();

    // Check for duplicate factor
    if (checkbox.checked && this.isDuplicateFactor(trimmedFactorName)) {
      alert('This factor is already in the list');
      checkbox.checked = false;
      return;
    }

    // Check if adding this factor would exceed limit
    if (checkbox.checked && currentFactorsCount >= this.maxFactorsValue) {
      alert('At most 15 options can be selected or filled');
      checkbox.checked = false;
      return;
    }

    if (checkbox.checked) {
      // Find the first empty text field and set its value
      for (let textField of this.textfieldTargets) {
        if (textField.value.trim() === "") {
          textField.value = trimmedFactorName;

          // Ensure the row (tr) containing this text field is visible
          let row = textField.closest("tr");
          if (row) {
            row.style.display = "table-row";
          }

          // Update corresponding hidden field
          const hiddenFieldId = `factor_list_${textField.id.split('_')[1]}`;
          const hiddenField = document.getElementById(hiddenFieldId);
          if (hiddenField) {
            hiddenField.value = factorId;
          }

          break;
        }
      }
      this.updateAddMoreButtonVisibility();
    } else {
      // If unchecked, only clear the value of the matching text field
      for (let textField of this.textfieldTargets) {
        if (textField.value.trim() === trimmedFactorName) {
          textField.value = ""; // Clear only the value

          // Update corresponding hidden field
          const hiddenFieldId = `factor_list_${textField.id.split('_')[1]}`;
          const hiddenField = document.getElementById(hiddenFieldId);
          if (hiddenField) {
            hiddenField.value = '';
          }

          break;
        }
      }
    }

    // Update add more button visibility
    // this.updateAddMoreButtonVisibility();
  }

  // Existing methods from your original controller
  toggle() {
    const helpSection = document.querySelector("#factorshelp");
    if (helpSection) {
      const isOpening = helpSection.style.display === "none";
      helpSection.style.display = helpSection.style.display === "none" ? "block" : "none";
      
      if (isOpening) {
        this.checkCheckboxesBasedOnInputFields();
        
        // Close all accordions first
        this.closeAllAccordions();
        
        // Open the first accordion
        const firstAccordionHeader = helpSection.querySelector('[data-action="click->factors#toggleAccordion"]');
        if (firstAccordionHeader) {
          const firstContent = firstAccordionHeader.nextElementSibling;
          if (firstContent) {
            // Skip animation for initial expansion
            firstContent.style.display = "block";
            this.activeAccordion = firstContent.id || 'first-accordion';
          }
        }
      } else {
        // When closing the help section, clear the tracking
        this.activeAccordion = null;
      }
    } else {
      console.error("Missing target: factorshelp");
    }
  }
  
  toggleAccordion(event) {
    event.preventDefault();
    const clickedHeader = event.currentTarget;
    const content = clickedHeader.nextElementSibling;
    
    if (!content) return;
    
    // Add ID to content if it doesn't have one
    if (!content.id) {
      content.id = 'accordion-' + Date.now();
    }
    
    // If this accordion is already active, do nothing
    if (this.activeAccordion === content.id) {
      return;
    }
    
    // Close all accordions first
    this.closeAllAccordions();
    
    // Then open the clicked one
    content.style.display = "block";
    this.activeAccordion = content.id;
  }
  
  closeAllAccordions() {
    // Find all accordion content elements
    const allAccordionContents = document.querySelectorAll('[data-action="click->factors#toggleAccordion"]');
    
    allAccordionContents.forEach(header => {
      const content = header.nextElementSibling;
      if (content) {
        content.style.display = "none";
      }
    });
    
    // Reset active accordion tracking
    this.activeAccordion = null;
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