import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["button"];

  connect() {
    console.log("Factors controller connected!");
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
    event.preventDefault();
    const content = event.currentTarget.nextElementSibling;

    if (content) {
      content.style.display = content.style.display === "block" ? "none" : "block";
    }
  }
}
