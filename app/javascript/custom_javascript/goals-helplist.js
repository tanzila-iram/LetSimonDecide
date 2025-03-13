document.addEventListener("DOMContentLoaded", function () {
  document.querySelectorAll(".trhide").forEach(el => el.style.display = "none");

  document.querySelectorAll(".ui-slider").forEach(slider => {
      let idp = slider.id.split("-")[1];
      let goalInput = document.querySelector(`.goal-${idp}:checked`);
      let slval;

      switch (goalInput ? goalInput.value : "") {
          case "opt_goal_progress_justbegun": slval = 25; break;
          case "opt_goal_progress_half": slval = 50; break;
          case "opt_goal_progress_almostdone": slval = 75; break;
          case "opt_goal_progress_done": slval = 100; break;
          default: slval = 0;
      }
      
      slider.dataset.value = slval;
      slider.addEventListener("input", function () {
          let optval;
          switch (parseInt(slider.dataset.value)) {
              case 0: optval = "opt_goal_progress_far"; break;
              case 25: optval = "opt_goal_progress_justbegun"; break;
              case 50: optval = "opt_goal_progress_half"; break;
              case 75: optval = "opt_goal_progress_almostdone"; break;
              case 100: optval = "opt_goal_progress_done"; break;
          }
          document.querySelector(`.goal-${idp}`).value = optval;
      });
  });

  let nchecks = [], ngoals = [];

  // Function to sync checkboxes based on input fields
  function syncCheckboxes() {
      document.querySelectorAll('.textfield_1').forEach(input => {
          let inputValue = input.value.trim().toLowerCase();
          if (inputValue !== "") {
              document.querySelectorAll('#helplist input[type="checkbox"]').forEach(checkbox => {
                  if (checkbox.value.trim().toLowerCase() === inputValue) {
                      checkbox.checked = true;
                      if (!nchecks.includes(checkbox.value)) {
                          nchecks.push(checkbox.value);
                      }
                  }
              });
          }
      });
  }
  
  // Run checkbox sync on page load
  syncCheckboxes();

  document.querySelectorAll('.textfield_1').forEach(input => {
      let curvalue = '';

      input.addEventListener('focus', function () {
          curvalue = this.value;
      });

      input.addEventListener('blur', function () {
          let newValue = this.value.trim().toLowerCase();
          
          if (newValue !== curvalue.toLowerCase()) {
              if (newValue !== '') {
                  let found = false;
                  
                  // Check if value exists in helplist checkboxes
                  document.querySelectorAll('#helplist input[type="checkbox"]').forEach(checkbox => {
                      if (checkbox.value.toLowerCase() === newValue) {
                          checkbox.checked = true;
                          if (!nchecks.includes(checkbox.value)) {
                              nchecks.push(checkbox.value);
                          }
                          found = true;
                      }
                  });

                  // If value isn't found in checkboxes, check for duplicates in text fields
                  if (!found) {
                      let existingGoals = Array.from(document.querySelectorAll('.textfield_1'))
                          .map(input => input.value.trim().toLowerCase());

                      if (existingGoals.filter(goal => goal === newValue).length > 1) {
                          alert("This goal is already in the list!");
                          this.value = curvalue;
                          return;
                      }

                      // Remove old value from ngoals if present
                      let curIndex = ngoals.indexOf(curvalue);
                      if (curIndex !== -1) {
                          ngoals.splice(curIndex, 1);
                      }

                      // Add new value to ngoals
                      ngoals.push(this.value.trim());
                  }
              }

              // Remove the old value from checkboxes if it was unchecked
              if (curvalue !== '') {
                  let curIndex = ngoals.indexOf(curvalue);
                  if (curIndex !== -1) {
                      ngoals.splice(curIndex, 1);
                  } else {
                      document.querySelectorAll("#helplist input:checked").forEach(checkbox => {
                          if (checkbox.value.toLowerCase() === curvalue.toLowerCase()) {
                              checkbox.checked = false;
                              let checkIndex = nchecks.indexOf(curvalue);
                              if (checkIndex !== -1) {
                                  nchecks.splice(checkIndex, 1);
                              }
                          }
                      });
                  }
              }
          }
      });
  });

  document.querySelectorAll("#helplist input[type=checkbox]").forEach(checkbox => {
      checkbox.addEventListener("click", function () {
          if (this.checked) {
              if (nchecks.length + ngoals.length === 6) {
                  alert("Max 6 options allowed");
                  this.checked = false;
              } else {
                  nchecks.push(this.value);
              }
          } else {
              let index = nchecks.indexOf(this.value);
              if (index !== -1) nchecks.splice(index, 1);
          }
      });
  });

  document.getElementById("fknext").addEventListener("click", function () {
      document.querySelectorAll(".textfield_1").forEach(field => {
          if (!ngoals.includes(field.value)) field.value = "";
      });

      nchecks.forEach((value, i) => {
          let sgoals = document.querySelectorAll(".textfield_1");
          for (let j = 0; j < sgoals.length; j++) {
              if (sgoals[j].value === "") {
                  sgoals[j].value = value;
                  break;
              }
          }
      });

      let totnchecks = nchecks.length + ngoals.length;
      if (totnchecks > 3) {
          for (let i = 4; i <= totnchecks; i++) {
              let obj = document.querySelector(`.obj_${i}`);
              if (obj) obj.style.display = "block";
          }
          if (totnchecks + 1 === 7) {
              let button = document.querySelector(".button_yellow4");
              if (button) button.style.display = "none";
          }
      }

      document.getElementById("simon_tooltip").style.display = "none";
      document.getElementById("helplist").style.display = "none";
      document.getElementById("goalsform").style.display = "block";
      // Programmatically click the "Add More Goals" button
      document.getElementById("addGoalBtn").click();
  });

  let more = 4; // Assuming .obj_4 is the first hidden one

  document.getElementById("addGoalBtn").addEventListener("click", function (event) {
      event.preventDefault();
      $(".obj_" + more).show();
      more++;
      if (more === 7) $(this).hide();
  });

  // Checkbox selection should also add input fields
  $("#helplist input[type=checkbox]").on("click", function () {
      let checkedCount = $("#helplist input[type=checkbox]:checked").length;
      let textFieldCount = $(".textfield_1:visible").length;

      let totalFields = checkedCount + textFieldCount;

      if (totalFields > 3) {
          for (let i = 4; i <= totalFields; i++) {
              $(".obj_" + i).show();
          }

          // Hide addGoalBtn when reaching max (6 fields)
          if (totalFields === 6) {
              $("#addGoalBtn").hide();
          }
      }
  });
});

function validate_submit() {
  if (ngoals.length + nchecks.length > 0) {
      if (validatewords(ngoals)) {
          document.getElementById("edit_lsd_goal_<%= session[:user_id] %>").submit();
      } else {
          alert("Review restricted words");
      }
  } else {
      alert("Min 1 goal required");
  }
  return false;
}