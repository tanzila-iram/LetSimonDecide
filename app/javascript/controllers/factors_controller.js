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
        
        // Get the content associated with this header (next sibling)
        const firstAccordionContent = firstAccordionHeader.nextElementSibling;
        
        if (firstAccordionContent) {
          
          // Collapse any other open accordions first
          this.collapseAllAccordions(helpSection);
          
          // Expand the content
          firstAccordionContent.style.display = "block";
          firstAccordionContent.style.opacity = "0";
          firstAccordionContent.style.height = "0px";
          
          // Force reflow
          void firstAccordionContent.offsetHeight;
          
          // Set up transition
          firstAccordionContent.style.transition = "height 0.3s ease-in-out, opacity 0.3s ease-in-out";
          
          // Expand and fade in
          requestAnimationFrame(() => {
            firstAccordionContent.style.height = firstAccordionContent.scrollHeight + "px";
            firstAccordionContent.style.opacity = "1";
          });
          
          // Reset height to auto after transition
          firstAccordionContent.addEventListener(
            "transitionend",
            function resetHeight(event) {
              if (event.propertyName === "height") {
                firstAccordionContent.style.height = "auto";
                firstAccordionContent.style.transition = "";
                firstAccordionContent.removeEventListener("transitionend", resetHeight);
              }
            }
          );
          
          // Store this as the currently expanded accordion
          this.currentlyExpandedAccordion = firstAccordionContent;
        } else {
          console.error("Could not find content for the first accordion header");
        }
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
    const isVisible = content.style.display !== "none" && content.style.height !== "0px";
    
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
        content.style.height = "auto";
        content.style.transition = "";
        content.style.opacity = "0";
        content.removeEventListener("transitionend", hide);
      }
    }
  );
}

// Helper method to expand a specific accordion content
expandAccordion(content) {
  // Expand Animation
  content.style.display = "block"; // Show content first
  content.style.opacity = "0"; // Start from invisible
  content.style.height = "auto"; // Start from collapsed
  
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

// Helper method to collapse all accordion contents in a container
collapseAllAccordions(container) {
  const allAccordionHeaders = container.querySelectorAll('[data-action="click->factors#toggleAccordion"]');
  allAccordionHeaders.forEach(header => {
    const content = header.nextElementSibling;
    if (content && content.style.display !== "none") {
      content.style.display = "none";
      content.style.height = "0px";
      content.style.opacity = "0";
    }
  });
  
  // Reset the current expanded accordion reference
  this.currentlyExpandedAccordion = null;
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