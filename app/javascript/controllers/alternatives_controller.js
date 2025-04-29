import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "textfield",
    "helplist",
    "alternativeList",
    "helpToggle",
    "helpContent",
    "checkbox",
    "backLink",
    "button",
    "row",
  ];

  connect() {
    this.helplistDisplay = false;
    this.curvalue = "";
    this.nalts = [];
    this.nchecks = [];
    this.pair = 1;
    this.textfieldTargets[0]?.focus();
    this.pair = this.findLastVisiblePair();

    document.querySelectorAll('.button-nav-save, .button-nav-next').forEach(button => {
      button.addEventListener('click', this.handleSubmit.bind(this))
    })
    // Check checkboxes based on input field values
    this.checkCheckboxesBasedOnInputFields();
    this.updateAddMoreButtonVisibility();
  }

  disconnect() {
    // Clean up event listeners
    document.querySelectorAll('.button-nav-save, .button-nav-next').forEach(button => {
      button.removeEventListener('click', this.handleSubmit)
    })
  }

  focus(event) {
    this.curvalue = event.target.value;
  }

  blur(event) {
    let input = event.target;
    if (input.value !== this.curvalue) {
      if (input.value !== "") {
        let found = this.checkExistingOptions(input);
        if (!found) {
          found = this.checkDuplicateEntries(input);
        }
        if (!found) {
          this.updateAlternativeList(input);
        }
      }
      this.cleanUpOldValues(input);
    }
  }

  // Handle Save/Next button clicks
  handleSubmit(event) {
    if (this.hasDuplicates()) {
      event.preventDefault()
      event.stopPropagation()
      return false
    }
    return true
  }

  updateAddMoreButtonVisibility() {
    const visibleFieldsCount = this.rowTargets.filter(row => 
      row.style.display !== 'none' && row.style.display !== ''
    ).length;
    
    const addMoreButton = document.getElementById("btn_addmore");
    if (addMoreButton) {
      addMoreButton.style.display = visibleFieldsCount >= 10 ? "none" : "block";
    }
  }
  // Store original value when field is focused
  textFieldFocus(event) {
    const input = event.target
    this.originalValues.set(input, input.value.trim())
  }

  // Handle text field changes
  textFieldChanged(event) {
    const input = event.target
    const newValue = input.value.trim().toLowerCase()
    const linkedCheckbox = this.findLinkedCheckbox(input)

    if (!linkedCheckbox) return

    if (newValue === "" || newValue !== this.getCheckboxValue(linkedCheckbox)) {
      linkedCheckbox.checked = false
      input.dataset.checkboxValue = ""
    } else {
      linkedCheckbox.checked = true
    }
  }

  // Main duplicate checking logic
  hasDuplicates() {
    // Check text fields against each other
    const fieldValues = new Set()
    let duplicateFound = false

    this.textfieldTargets.forEach(textfield => {
      const value = textfield.value.trim().toLowerCase()
      if (!value) return

      if (fieldValues.has(value)) {
        this.showAlert("Please remove duplicate alternatives before proceeding.")
        duplicateFound = true
        return
      }
      fieldValues.add(value)
    })

    if (duplicateFound) return true

  }

  // Helper methods
  findLinkedCheckbox(input) {
    const linkedCheckboxId = input.dataset.checkboxValue
    return this.checkboxTargets.find(cb => 
      cb.value.split("_")[0] === linkedCheckboxId
    )
  }

  getCheckboxValue(checkbox) {
    return checkbox.value.split("_").slice(1).join("_").toLowerCase()
  }

  showAlert(message) {
    alert(message)
  }

  confirmDelete(event) {
    console.log("delete action is called");
    if (!confirm("Are you sure you want to delete this alternative?")) {
      event.preventDefault();
    } else {
      Rails.ajax({
        url: event.currentTarget.getAttribute("href"),
        type: "DELETE",
        success: () => window.location.reload(),
        error: () => alert("Deletion failed"),
      });
    }
  }

  checkExistingOptions(input) {
    for (let checkbox of this.checkboxTargets) {
      let option = checkbox.value.split("_");
      if (input.value.toLowerCase() === option[2].toLowerCase()) {
        checkbox.checked = true;
        this.getAlternativeList(input).value = option[0];
        this.nchecks.push(option[2]);
        return true;
      }
    }
    return false;
  }



  updateAlternativeList(input) {
    let index = this.nalts.indexOf(this.curvalue);
    if (index !== -1) this.nalts.splice(index, 1);
    this.nalts.push(input.value);
    this.getAlternativeList(input).value = 0;
  }

  cleanUpOldValues(input) {
    let index = this.nalts.indexOf(this.curvalue);
    if (index !== -1) {
      this.nalts.splice(index, 1);
    } else {
      for (let checkbox of this.checkboxTargets) {
        if (this.curvalue.toLowerCase() === checkbox.value.toLowerCase().split("_")[2]) {
          checkbox.checked = false;
          this.getAlternativeList(input).value = "";
          this.nchecks.splice(this.nchecks.indexOf(this.curvalue), 1);
          break;
        }
      }
    }
  }

  toggleHelp(event) {
    event.preventDefault();
    this.helplistDisplay = !this.helplistDisplay;
    this.helpContentTarget.style.display = this.helplistDisplay ? "block" : "none";

    // Check checkboxes based on input field values when help section is toggled
    if (this.helplistDisplay) {
      this.checkCheckboxesBasedOnInputFields();
    }
  }

  checkBoxChanged(event) {
    let checkbox = event.target;
    let option;
    if (checkbox.value.includes("&&")) {
      option = checkbox.value.split("_&&_");
    } else {
      option = checkbox.value.split("_");
    }
  
    let optionId = option[0];
    let optionValue = option.slice(1).join("_").trim();
  
    if (checkbox.checked) {
      if (this.filledFieldsCount() >= 10) {
        alert("You can select a maximum of 10 options.");
        checkbox.checked = false;
      } else {
        this.nchecks.push(optionValue);
  
        // First check if there's an empty field available
        let emptyField = this.textfieldTargets.find((t) => t.value.trim() === "" && t.closest('tr').style.display !== 'none');
        
        if (emptyField) {
          // Use existing empty field
          emptyField.value = optionValue.trim();
          this.getAlternativeList(emptyField).value = optionId;
          emptyField.dataset.checkboxValue = optionId;
        } else {
          // Only add a new field if no empty ones are available
          this.addAlternative();
          
          // Now find the newly added empty field
          emptyField = this.textfieldTargets.find((t) => t.value.trim() === "" && t.closest('tr').style.display !== 'none');
          if (emptyField) {
            emptyField.value = optionValue.trim();
            this.getAlternativeList(emptyField).value = optionId;
            emptyField.dataset.checkboxValue = optionId;
          }
        }
      }
    } else {
      this.uncheckLinkedCheckbox(optionValue);
      this.clearLinkedTextField(optionId);
    }
  }

  uncheckLinkedCheckbox(value) {
    let checkbox = this.checkboxTargets.find((cb) => cb.value.includes(value));
    if (checkbox) {
      checkbox.checked = false;
    }
  }

  clearLinkedTextField(optionId) {
    let linkedField = this.textfieldTargets.find((t) => t.dataset.checkboxValue === optionId);
    if (linkedField) {
      linkedField.value = "";
      linkedField.dataset.checkboxValue = "";
      this.getAlternativeList(linkedField).value = "";
    }
  }

  filledFieldsCount() {
    return this.textfieldTargets.filter((t) => t.value.trim() !== "").length;
  }

  isCheckboxLinked(value) {
    return this.textfieldTargets.some((t) => t.dataset.checkboxValue === value.split("_")[0]);
  }

  adjustPairs() {
    let total = Math.ceil((this.nchecks.length + this.nalts.length) / 2);
    for (let i = 2; i <= total; i++) {
      document.querySelectorAll(`.pair_${i}`).forEach((el) => (el.style.display = "block"));
    }
    if (total === 6) {
      document.getElementById("btn_addmore").style.display = "none";
    }
  }

  updateBackLink() {
    let alt1 = this.textfieldTargets[0].value;
    let dir = this.backLinkTarget.getAttribute("href");
    this.backLinkTarget.setAttribute("href", `${dir}?val1=${alt1}`);
  }

  getAlternativeList(input) {
    let idIndex = input.id.split("_")[1];
    return document.getElementById(`alternative_list_${idIndex}`);
  }

  findLastVisiblePair() {
    let lastVisible = 1; // Default to the first row being visible
    
    for (let i = 1; i <= 10; i++) {
      const pairElement = document.querySelector(`.pair_${i}`);
      if (pairElement && pairElement.style.display !== 'none') {
        lastVisible = i;
      }
    }
    
    return lastVisible;
  }

  addAlternative() {
    let nextPair;

    // If it's the first addition and current pair is 1, start with pair_1
    if (this.pair === 1) {
      nextPair = 1;
    } else {
      nextPair = this.pair + 1;
    }

    let nextField = document.querySelector(`.pair_${nextPair}`);

    // Ensure we are targeting the first hidden field
    while (nextField && nextField.style.display === "table-row") {
      nextPair++;
      nextField = document.querySelector(`.pair_${nextPair}`);
    }

    if (nextField) {
      nextField.style.display = "table-row";
      this.pair = nextPair;
    }

    // Hide button when max pairs are visible
    if (this.pair >= 10) {
      document.getElementById("btn_addmore").style.display = "none";
    }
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
    event.defaultPrevented;
    const content = event.currentTarget.nextElementSibling;

    if (content) {
      content.style.display = content.style.display === "block" ? "none" : "block";
    }
  }

  checkCheckboxesBasedOnInputFields() {
    this.textfieldTargets.forEach((textField) => {
      const textFieldValue = textField.value.trim().toLowerCase();

      this.checkboxTargets.forEach((checkbox) => {
        const checkboxValue = checkbox.value.split("_").slice(1).join("_").toLowerCase();

        if (textFieldValue === checkboxValue) {
          checkbox.checked = true;
          textField.dataset.checkboxValue = checkbox.value.split("_")[0]; // Link the checkbox to the text field
        }
      });
    });
  }
}