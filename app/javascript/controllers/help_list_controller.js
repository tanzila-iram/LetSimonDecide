import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  connect() {
    console.log("✅ Stimulus Controller 'help_list' connected!");
  }

  showHelpList(event) {
    event.preventDefault();
    console.log("✅ showHelpList function called!");

    // Hide and update the tooltip content
    const simonTooltip = document.getElementById('simon_tooltip');
    if (simonTooltip) {
      simonTooltip.style.display = 'none';
      simonTooltip.innerHTML = '<div>' + (window.title_2 || '') + '</div>';
    }

    // Show the help list
    const helpList = document.getElementById('helplist');
    console.log("helpList",helpList)
    if (helpList) {
      helpList.style.display = 'block';
      document.querySelector(".button-nav-save")?.style.display = "none";

    }

    // Make head content visible
    const headContent = document.getElementById('headcontent');
    if (headContent) {
      headContent.style.visibility = 'visible';
    }

    // Hide the goals form
    const goalsForm = document.getElementById('goalsform');
    console.log("goalsForm",goalsForm)
    if (goalsForm) {
      goalsForm.style.display = 'none';
    }
   

    // Hide the endcontent_orange2 when helplist is shown
    const endContent = document.getElementById('endcontent_orang');
    console.log("endContent",endContent)
    if (endContent) {
      endContent.style.display = 'none';
    }
  }
  
}