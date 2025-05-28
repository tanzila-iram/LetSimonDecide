// app/javascript/controllers/flash_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // fade in
    this.element.style.opacity   = "1"
    this.element.style.transform = "translateY(0)"
    // auto-dismiss in 4s
    this.dismissTimeout = setTimeout(() => this.dismiss(), 4000)
  }

  disconnect() {
    clearTimeout(this.dismissTimeout)
  }

  dismiss() {
    // fade out
    this.element.style.opacity   = "0"
    this.element.style.transform = "translateY(-10px)"
    // then remove after the same 0.3s you declared inline
    setTimeout(() => this.element.remove())
  }
}
