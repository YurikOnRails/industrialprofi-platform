import { Controller } from "@hotwired/stimulus"

// Mobile Menu Stimulus Controller
// Handles sidebar/menu toggle for mobile devices
// Supports both left-slide (dashboard) and right-slide (homepage) menus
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
    // Show overlay
    this.overlayTarget.classList.remove("hidden")

    // Animate sidebar in
    // Check if sidebar slides from right (homepage) or left (dashboard)
    if (this.sidebarTarget.classList.contains("translate-x-full")) {
      // Right slide (homepage style)
      this.sidebarTarget.classList.remove("translate-x-full")
      this.sidebarTarget.classList.add("translate-x-0")
    } else {
      // Left slide (dashboard style)
      this.sidebarTarget.classList.remove("-translate-x-full")
      this.sidebarTarget.classList.add("translate-x-0")
    }

    document.body.classList.add("overflow-hidden")
  }

  close() {
    // Check direction and animate out
    if (this.sidebarTarget.dataset.direction === "right" ||
      this.sidebarTarget.classList.contains("right-0")) {
      // Right slide out
      this.sidebarTarget.classList.add("translate-x-full")
      this.sidebarTarget.classList.remove("translate-x-0")
    } else {
      // Left slide out
      this.sidebarTarget.classList.add("-translate-x-full")
      this.sidebarTarget.classList.remove("translate-x-0")
    }

    // Hide overlay
    this.overlayTarget.classList.add("hidden")
    document.body.classList.remove("overflow-hidden")
  }

  handleEscape(event) {
    if (event.key === "Escape") {
      this.close()
    }
  }
}
