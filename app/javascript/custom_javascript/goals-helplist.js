// document.addEventListener("DOMContentLoaded", () => {
//     document.querySelectorAll(".trhide").forEach((el) => (el.style.display = "none"))
  
//     document.querySelectorAll(".ui-slider").forEach((slider) => {
//       const idp = slider.id.split("-")[1]
//       const goalInput = document.querySelector(`.goal-${idp}:checked`)
//       let slval
  
//       switch (goalInput ? goalInput.value : "") {
//         case "opt_goal_progress_justbegun":
//           slval = 25
//           break
//         case "opt_goal_progress_half":
//           slval = 50
//           break
//         case "opt_goal_progress_almostdone":
//           slval = 75
//           break
//         case "opt_goal_progress_done":
//           slval = 100
//           break
//         default:
//           slval = 0
//       }
  
//       slider.dataset.value = slval
//       slider.addEventListener("input", () => {
//         let optval
//         switch (Number.parseInt(slider.dataset.value)) {
//           case 0:
//             optval = "opt_goal_progress_far"
//             break
//           case 25:
//             optval = "opt_goal_progress_justbegun"
//             break
//           case 50:
//             optval = "opt_goal_progress_half"
//             break
//           case 75:
//             optval = "opt_goal_progress_almostdone"
//             break
//           case 100:
//             optval = "opt_goal_progress_done"
//             break
//         }
//         document.querySelector(`.goal-${idp}`).value = optval
//       })
//     })
  
//     const nchecks = [],
//       ngoals = []
  
//     // Initialize ngoals with existing custom goals on page load
//     document.querySelectorAll(".textfield_1").forEach((input) => {
//       const value = input.value.trim()
//       if (value !== "") {
//         // Check if it's not in the helplist (custom goal)
//         let isCustom = true
//         document.querySelectorAll('#helplist input[type="checkbox"]').forEach((checkbox) => {
//           if (checkbox.value.trim().toLowerCase() === value.toLowerCase()) {
//             isCustom = false
//           }
//         })
  
//         if (isCustom && !ngoals.includes(value)) {
//           ngoals.push(value)
//         }
//       }
//     })
  
//     // Function to sync checkboxes based on input fields
//     function syncCheckboxes() {
//       document.querySelectorAll(".textfield_1").forEach((input) => {
//         const inputValue = input.value.trim().toLowerCase()
//         if (inputValue !== "") {
//           document.querySelectorAll('#helplist input[type="checkbox"]').forEach((checkbox) => {
//             if (checkbox.value.trim().toLowerCase() === inputValue) {
//               checkbox.checked = true
//               if (!nchecks.includes(checkbox.value)) {
//                 nchecks.push(checkbox.value)
//               }
//             }
//           })
//         }
//       })
//     }
  
//     // Run checkbox sync on page load
//     syncCheckboxes()
  
//     // Modify the blur event handler for text fields to better handle custom goals
//     document.querySelectorAll(".textfield_1").forEach((input) => {
//       let curvalue = ""
  
//       input.addEventListener("focus", function () {
//         curvalue = this.value
//       })
  
//       input.addEventListener("blur", function () {
//         const newValue = this.value.trim()
  
//         if (newValue === "") return // Skip empty values
  
//         if (newValue.toLowerCase() !== (curvalue ? curvalue.toLowerCase() : "")) {
//           // Check if value exists in helplist checkboxes
//           let found = false
//           document.querySelectorAll('#helplist input[type="checkbox"]').forEach((checkbox) => {
//             if (checkbox.value.toLowerCase() === newValue.toLowerCase()) {
//               checkbox.checked = true
//               if (!nchecks.includes(checkbox.value)) {
//                 nchecks.push(checkbox.value)
//               }
//               found = true
//             }
//           })
  
//           // If value isn't found in checkboxes, it's a custom goal
//           if (!found) {
//             // Check for duplicates in text fields
//             const existingGoals = Array.from(document.querySelectorAll(".textfield_1")).map((input) =>
//               input.value.trim().toLowerCase(),
//             )
  
//             if (existingGoals.filter((goal) => goal === newValue.toLowerCase()).length > 1) {
//               alert("This goal is already in the list!")
//               this.value = curvalue
//               return
//             }
  
//             // Remove old value from ngoals if present
//             if (curvalue) {
//               const curIndex = ngoals.indexOf(curvalue)
//               if (curIndex !== -1) {
//                 ngoals.splice(curIndex, 1)
//               }
//             }
  
//             // Add new value to ngoals
//             if (!ngoals.includes(newValue)) {
//               ngoals.push(newValue)
//               console.log("Added custom goal:", newValue, "Current ngoals:", ngoals)
//             }
//           }
  
//           // Handle removing the old value if it was changed
//           if (curvalue && curvalue !== newValue) {
//             // Check if old value was from helplist
//             let oldValueFromHelplist = false
//             document.querySelectorAll("#helplist input[type=checkbox]").forEach((checkbox) => {
//               if (checkbox.value.toLowerCase() === curvalue.toLowerCase()) {
//                 oldValueFromHelplist = true
//                 checkbox.checked = false
//                 const checkIndex = nchecks.indexOf(checkbox.value)
//                 if (checkIndex !== -1) {
//                   nchecks.splice(checkIndex, 1)
//                 }
//               }
//             })
  
//             // If old value was a custom goal, remove it from ngoals
//             if (!oldValueFromHelplist) {
//               const curIndex = ngoals.indexOf(curvalue)
//               if (curIndex !== -1) {
//                 ngoals.splice(curIndex, 1)
//               }
//             }
//           }
//         }
//       })
//     })
  
//     document.querySelectorAll("#helplist input[type=checkbox]").forEach((checkbox) => {
//       checkbox.addEventListener("click", function () {
//         if (this.checked) {
//           if (nchecks.length + ngoals.length === 6) {
//             alert("Max 6 options allowed")
//             this.checked = false
//           } else {
//             nchecks.push(this.value)
//           }
//         } else {
//           const index = nchecks.indexOf(this.value)
//           if (index !== -1) nchecks.splice(index, 1)
//         }
//       })
//     })
  
//     // Modify the fknext button click handler to properly handle custom goals
//     document.getElementById("fknext").addEventListener("click", () => {
//       // Check if there are any goals before proceeding
//       if (nchecks.length + ngoals.length === 0) {
//         // Also check if any text fields have values that might not be in arrays yet
//         const anyFieldsFilled = Array.from(document.querySelectorAll(".textfield_1")).some(
//           (field) => field.value.trim() !== "",
//         )
  
//         if (!anyFieldsFilled) {
//           alert("Min 1 goal required")
//           return false
//         }
  
//         // If fields are filled but arrays are empty, update the arrays
//         document.querySelectorAll(".textfield_1").forEach((field) => {
//           const value = field.value.trim()
//           if (value !== "") {
//             // Check if it's from helplist or custom
//             let isFromHelplist = false
//             document.querySelectorAll("#helplist input[type=checkbox]").forEach((checkbox) => {
//               if (checkbox.value.toLowerCase() === value.toLowerCase()) {
//                 isFromHelplist = true
//                 if (!nchecks.includes(checkbox.value)) {
//                   nchecks.push(checkbox.value)
//                 }
//               }
//             })
  
//             if (!isFromHelplist && !ngoals.includes(value)) {
//               ngoals.push(value)
//             }
//           }
//         })
//       }
  
//       // Clear all fields first
//       document.querySelectorAll(".textfield_1").forEach((field) => {
//         field.value = ""
//       })
  
//       // First, add all custom goals back to the fields
//       let fieldIndex = 0
//       ngoals.forEach((goal) => {
//         const sgoals = document.querySelectorAll(".textfield_1")
//         if (fieldIndex < sgoals.length) {
//           sgoals[fieldIndex].value = goal
//           fieldIndex++
//         }
//       })
  
//       // Then add checked items from helplist
//       nchecks.forEach((value) => {
//         const sgoals = document.querySelectorAll(".textfield_1")
//         if (fieldIndex < sgoals.length) {
//           sgoals[fieldIndex].value = value
//           fieldIndex++
//         }
//       })
  
//       const totnchecks = nchecks.length + ngoals.length
//       if (totnchecks > 3) {
//         for (let i = 4; i <= totnchecks; i++) {
//           const obj = document.querySelector(`.obj_${i}`)
//           if (obj) obj.style.display = "block"
//         }
//         if (totnchecks + 1 === 7) {
//           const button = document.querySelector(".button_yellow4")
//           if (button) button.style.display = "none"
//         }
//       }
  
//       document.getElementById("simon_tooltip").style.display = "none"
//       document.getElementById("helplist").style.display = "none"
//       document.getElementById("goalsform").style.display = "block"
//       // Programmatically click the "Add More Goals" button
//       document.getElementById("addGoalBtn").click()
//     })
  
//     let more = 4 // Assuming .obj_4 is the first hidden one
  
//     document.getElementById("addGoalBtn").addEventListener("click", function (event) {
//       event.preventDefault()
//       // Add this line to declare $ if jQuery is not already loaded globally
//       const $ = window.jQuery || window.$
//       $(".obj_" + more).show()
//       more++
//       if (more === 7) $(this).hide()
//     })
  
//     // Checkbox selection should also add input fields
//     $("#helplist input[type=checkbox]").on("click", () => {
//       // Add this line to declare $ if jQuery is not already loaded globally
//       const $ = window.jQuery || window.$
//       const checkedCount = $("#helplist input[type=checkbox]:checked").length
//       const customGoalsCount = ngoals.length
//       const totalFields = checkedCount + customGoalsCount
  
//       if (totalFields > 3) {
//         for (let i = 4; i <= totalFields; i++) {
//           $(".obj_" + i).show()
//         }
  
//         // Hide addGoalBtn when reaching max (6 fields)
//         if (totalFields === 6) {
//           $("#addGoalBtn").hide()
//         }
//       }
//     })
  
//     // Add this at the end of the DOMContentLoaded event listener
//     const goalsForm =
//       document.getElementById("goalsform") || document.getElementById("edit_lsd_goal_<%= session[:user_id] %>")
//     if (goalsForm) {
//       goalsForm.addEventListener("submit", (event) => {
//         event.preventDefault()
//         return validate_submit()
//       })
//     }
//   })
  
//   let validatewords
  
//   // Modify the validate_submit function to better handle custom goals
//   function validate_submit() {
//     // First, update ngoals and nchecks arrays based on current field values
//     const updatedNgoals = []
//     const updatedNchecks = []
  
//     document.querySelectorAll(".textfield_1").forEach((field) => {
//       const value = field.value.trim()
//       if (value !== "") {
//         // Check if it's from helplist or custom
//         let isFromHelplist = false
//         document.querySelectorAll("#helplist input[type=checkbox]").forEach((checkbox) => {
//           if (checkbox.value.toLowerCase() === value.toLowerCase()) {
//             isFromHelplist = true
//             if (!updatedNchecks.includes(checkbox.value)) {
//               updatedNchecks.push(checkbox.value)
//             }
//           }
//         })
  
//         if (!isFromHelplist && !updatedNgoals.includes(value)) {
//           updatedNgoals.push(value)
//         }
//       }
//     })
  
//     // Update the global arrays
//     ngoals = updatedNgoals
//     nchecks = updatedNchecks
  
//     // Check if any goals are selected or entered
//     if (ngoals.length + nchecks.length === 0) {
//       alert("Min 1 goal required")
//       return false
//     }
  
//     if (typeof validatewords === "function" && validatewords(ngoals)) {
//       document.getElementById("edit_lsd_goal_<%= session[:user_id] %>").submit()
//     } else if (typeof validatewords === "function") {
//       alert("Review restricted words")
//     } else {
//       // If validatewords function doesn't exist, just submit the form
//       document.getElementById("edit_lsd_goal_<%= session[:user_id] %>").submit()
//     }
//     return false
//   }
    