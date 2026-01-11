import { Controller } from "@hotwired/stimulus"

// Mobile Menu Stimulus Controller
// Handles sidebar toggle for mobile devices
export default class extends Controller {
  static targets = ["sidebar", "overlay", "openButton", "closeButton"]

  connect() {
    // Close menu on escape key
    document.addEventListener("keydown", this.handleEscape.bind(this))
  }

  disconnect() {
    document.removeEventListener("keydown", this.handleEscape.bind(this))
  }

  open() {
    this.sidebarTarget.classList.remove("-translate-x-full")
    this.sidebarTarget.classList.add("translate-x-0")
    this.overlayTarget.classList.remove("hidden")
    document.body.classList.add("overflow-hidden")
  }

  close() {
    this.sidebarTarget.classList.add("-translate-x-full")
    this.sidebarTarget.classList.remove("translate-x-0")
    this.overlayTarget.classList.add("hidden")
    document.body.classList.remove("overflow-hidden")
  }

  handleEscape(event) {
    if (event.key === "Escape") {
      this.close()
    }
  }
}
