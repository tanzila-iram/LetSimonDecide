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

    // Check checkboxes based on input field values
    this.checkCheckboxesBasedOnInputFields();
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

  textFieldChanged(event) {
    let input = event.target;
    let linkedCheckboxId = input.dataset.checkboxValue;
    let linkedCheckbox = this.checkboxTargets.find((cb) => cb.value.split("_")[0] === linkedCheckboxId);
    let newValue = input.value.trim().toLowerCase();
  
    // Check if the new value is already in another field to prevent duplicates
    let isDuplicate = this.textfieldTargets.some(
      (t) => t !== input && t.value.trim().toLowerCase() === newValue && newValue !== ""
    );
  
    if (isDuplicate) {
      alert("This item is already in the list.");
      input.value = ""; // Reset input field to prevent duplicates
      if (linkedCheckbox) {
        linkedCheckbox.checked = false;
      }
      return;
    }
  
    if (!linkedCheckbox) return;
  
    if (newValue === "" || newValue !== linkedCheckbox.value.split("_").slice(1).join("_").toLowerCase()) {
      linkedCheckbox.checked = false;
      input.dataset.checkboxValue = ""; // Clear stored checkbox reference
    } else {
      linkedCheckbox.checked = true;
    }
  }
  
  checkDuplicateEntries(input) {
    const newValue = input.value.trim().toLowerCase();
    if (newValue === "") return false;
  
    // Check against other text fields
    for (let textfield of this.textfieldTargets) {
      if (textfield !== input && textfield.value.trim().toLowerCase() === newValue) {
        alert("This item is already in the list.");
        input.value = this.curvalue;
        return true;
      }
    }
  
    // Check against checkbox values
    for (let checkbox of this.checkboxTargets) {
      const checkboxValue = checkbox.value.split("_").slice(1).join("_").toLowerCase();
      if (newValue === checkboxValue) {
        alert("This item is already available in the options list.");
        input.value = this.curvalue;
        return true;
      }
    }
  
    return false;
  }

  confirmDelete(event) {
    console.log("delete action is called");
    if (!confirm("Are you sure?")) {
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

        this.addAlternative();

        let emptyField = this.textfieldTargets.find((t) => t.value.trim() === "");
        if (emptyField) {
          emptyField.value = optionValue.trim();
          this.getAlternativeList(emptyField).value = optionId;
          emptyField.dataset.checkboxValue = optionId;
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
    let pairs = document.querySelectorAll("[class^='pair_']");
    let lastVisible = 1; // Default to the first row being visible

    pairs.forEach((pair, index) => {
      if (pair.style.display !== "none") {
        lastVisible = index + 1;
      }
    });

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