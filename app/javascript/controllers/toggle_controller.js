import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  toggle(event) {
    event.stopPropagation()

    const menu = this.menuTarget

    // Fecha outros dropdowns abertos
    document.querySelectorAll("[data-toggle-target='menu']").forEach((el) => {
      if (el !== menu) el.classList.add("hidden")
      el.classList.remove("opacity-100", "scale-100")
      el.classList.add("opacity-0", "scale-95")
    })

    // Alterna o atual
    if (menu.classList.contains("hidden")) {
      menu.classList.remove("hidden")
      setTimeout(() => {
        menu.classList.remove("opacity-0", "scale-95")
        menu.classList.add("opacity-100", "scale-100")
      }, 10)
    } else {
      menu.classList.add("opacity-0", "scale-95")
      setTimeout(() => menu.classList.add("hidden"), 150)
    }
  }

  connect() {
    document.addEventListener("click", (e) => {
      if (!this.element.contains(e.target)) this.close()
    })
  }

  close() {
    this.menuTarget.classList.add("opacity-0", "scale-95")
    setTimeout(() => this.menuTarget.classList.add("hidden"), 150)
  }
}
