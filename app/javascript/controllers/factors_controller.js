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
      helpSection.style.display = helpSection.style.display === "none" ? "block" : "none";
      
      if (helpSection.style.display === "block") {
        this.checkCheckboxesBasedOnInputFields();
        
        // Use the data-action attribute to find accordion headers
        const firstAccordionHeader = helpSection.querySelector('[data-action="click->factors#toggleAccordion"]');
        
        if (firstAccordionHeader) {
          // Simulate a click on the first accordion header
          // This uses the existing toggle mechanism to ensure consistency
          firstAccordionHeader.click();
        } else {
          console.error("Could not find any accordion headers in factorshelp");
        }
      }
    } else {
      console.error("Missing target: factorshelp");
    }
  }
  
  toggleAccordion(event) {
    event.preventDefault();
    const clickedHeader = event.currentTarget;
    const content = clickedHeader.nextElementSibling;
    
    if (content) {
      // Explicitly check the actual visibility
      const isVisible = window.getComputedStyle(content).display !== "none" && 
                       (content.offsetHeight > 0);
      
      if (isVisible) {
        // If already visible, just collapse this one
        this.collapseAccordion(content);
        this.currentlyExpandedAccordion = null;
      } else {
        // If opening a new accordion, first collapse any currently open one
        if (this.currentlyExpandedAccordion && this.currentlyExpandedAccordion !== content) {
          this.collapseAccordion(this.currentlyExpandedAccordion);
        }
        
        // Then expand the clicked one
        this.expandAccordion(content);
        
        // Update reference to currently expanded accordion
        this.currentlyExpandedAccordion = content;
      }
    }
  }
  
  // Helper method to collapse a specific accordion content
  collapseAccordion(content) {
    if (!content) return;
    
    // Cancel any ongoing transitions
    content.style.transition = "none";
    content.offsetHeight; // Force reflow
    
    // Set up for collapse animation
    content.style.height = `${content.scrollHeight}px`;
    content.style.overflow = "hidden";
    content.offsetHeight; // Force reflow
    
    // Start animation
    content.style.transition = "height 0.3s ease-in-out, opacity 0.3s ease-in-out";
    content.style.height = "0px";
    content.style.opacity = "0";
    
    const onTransitionEnd = function(event) {
      if (event.propertyName === "height") {
        content.style.display = "none";
        content.style.transition = "";
        content.removeEventListener("transitionend", onTransitionEnd);
      }
    };
    
    content.addEventListener("transitionend", onTransitionEnd);
  }
  
  // Helper method to expand a specific accordion content
  expandAccordion(content) {
    if (!content) return;
    
    // Cancel any ongoing transitions
    content.style.transition = "none";
    
    // Set initial state
    content.style.display = "block";
    content.style.height = "0px";
    content.style.opacity = "0";
    content.style.overflow = "hidden";
    
    content.offsetHeight; // Force reflow
    
    // Start animation
    content.style.transition = "height 0.3s ease-in-out, opacity 0.3s ease-in-out";
    const targetHeight = content.scrollHeight;
    content.style.height = `${targetHeight}px`;
    content.style.opacity = "1";
    
    const onTransitionEnd = function(event) {
      if (event.propertyName === "height") {
        content.style.height = "auto";
        content.style.overflow = "";
        content.style.transition = "";
        content.removeEventListener("transitionend", onTransitionEnd);
      }
    };
    
    content.addEventListener("transitionend", onTransitionEnd);
  }
  
  // Helper method to collapse all accordion contents in a container
  collapseAllAccordions(container) {
    // Reset the current expanded accordion reference first
    this.currentlyExpandedAccordion = null;
    
    const allAccordionContents = [];
    const allAccordionHeaders = container.querySelectorAll('[data-action="click->factors#toggleAccordion"]');
    
    // Collect all accordion contents
    allAccordionHeaders.forEach(header => {
      const content = header.nextElementSibling;
      if (content) {
        allAccordionContents.push(content);
      }
    });
    
    // Collapse each content section without animation
    allAccordionContents.forEach(content => {
      content.style.transition = "none";
      content.style.display = "none";
      content.style.height = "0px";
      content.style.opacity = "0";
      content.style.overflow = "hidden";
    });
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