// Function to check for duplicate situations
function hasDuplicateSituations(formType = 'new') {
    const situations = [];
  
    if (formType === 'new') {
      // For NEW form (single model object)
      const fields = [
        document.getElementById('lsd_currentsituation_cs_currentsituation'),
        document.getElementById('lsd_currentsituation_situation2'),
        document.getElementById('lsd_currentsituation_situation3')
      ];
  
      fields.forEach(field => {
        if (field && field.value.trim()) situations.push(field.value.trim());
      });
    } 
    else if (formType === 'edit') {
      // For EDIT form (dynamic fields)
      document.querySelectorAll('[id^="lsd_currentsituation_"], [name^="new_lsd_currentsituation_"]').forEach(field => {
        if (field.value.trim()) situations.push(field.value.trim());
      });
    }
  
    return new Set(situations).size !== situations.length;
  }
  
  // Combined validation function
  function validateCurrentSituationsForm(event, formType = 'new') {
    // Prevent form submission if duplicates exist
    if (hasDuplicateSituations(formType)) {
      event.preventDefault();
      alert('Please remove duplicate situations before proceeding.');
      return false;
    }
  
    // Additional existing validations (restricted words, etc.)
    if (formType === 'edit') {
      let filled = 0;
      let flag = true;
  
      document.querySelectorAll('.textfield_4').forEach(field => {
        field.value = field.value.trim();
        if (field.value) {
          if (!validatewords([field.value])) flag = false; // Check restricted words
          filled++;
        }
      });
  
      if (!flag) {
        alert("Please review restricted words.");
        return false;
      }
  
      if (filled === 0) {
        alert("At least 1 situation is required.");
        return false;
      }
    }
  
    return true;
  }
  
  // Initialize event listeners for NEW form
  document.addEventListener('DOMContentLoaded', function() {
    // For NEW form
    const newForm = document.getElementById('current_situation_form');
    if (newForm) {
      newForm.querySelectorAll('.button-nav-save, .button-nav-next').forEach(button => {
        button.addEventListener('click', function(e) {
          validateCurrentSituationsForm(e, 'new');
        });
      });
    }
  
    // For EDIT form
    const editForm = document.querySelector('form.edit_lsd_currentsituation');
    if (editForm) {
      editForm.querySelectorAll('.button-nav-save').forEach(button => {
        button.addEventListener('click', function(e) {
          validateCurrentSituationsForm(e, 'edit');
        });
      });
    }
  });