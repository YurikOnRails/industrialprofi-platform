import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["panel", "backdrop", "title", "description", "links"]

    open(event) {
        const { title, description, links } = event.detail

        this.titleTarget.textContent = title
        this.descriptionTarget.textContent = description

        // Clear and fill links
        this.linksTarget.innerHTML = ""
        links.forEach(link => {
            const li = document.createElement("li")
            li.innerHTML = `
        <a href="${link.url}" target="_blank" class="flex items-center p-3 rounded-lg border border-slate-200 hover:border-blue-400 hover:bg-blue-50 transition-all group">
          <span class="text-slate-700 group-hover:text-blue-700 font-medium">${link.label}</span>
          <svg xmlns="http://www.w3.org/2000/svg" class="h-4 w-4 ml-auto text-slate-400 group-hover:text-blue-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />
          </svg>
        </a>
      `
            this.linksTarget.appendChild(li)
        })

        this.panelTarget.classList.remove("translate-x-full")
        this.backdropTarget.classList.remove("opacity-0", "pointer-events-none")
    }

    close() {
        this.panelTarget.classList.add("translate-x-full")
        this.backdropTarget.classList.add("opacity-0", "pointer-events-none")
    }
}
