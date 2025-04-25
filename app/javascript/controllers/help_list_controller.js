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
    if (helpList) {
      helpList.style.display = 'block';
    }

    // Make head content visible
    const headContent = document.getElementById('headcontent');
    if (headContent) {
      headContent.style.visibility = 'visible';
    }

    // Hide the goals form
    const goalsForm = document.getElementById('goalsform');
    if (goalsForm) {
      goalsForm.style.display = 'none';
    }

    // Hide the endcontent_orange2 when helplist is shown
    const endContent = document.getElementById('endcontent_orange2');
    if (endContent) {
      endContent.style.display = 'none';
    }

    // Inside your showHelpList method:
    const navButtons = document.getElementById('nav_top_buttons');
    if (navButtons) {
      navButtons.style.display = 'none';
    }
  }
}