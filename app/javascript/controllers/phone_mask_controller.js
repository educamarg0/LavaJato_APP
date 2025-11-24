import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.applyMask()
  }

  applyMask() {
    const phoneInput = this.element.querySelector('input[name="order[customer_attributes][phone]"]')

    if (!phoneInput) return

    phoneInput.addEventListener("input", (e) => {
      let x = e.target.value.replace(/\D/g, "").slice(0, 11)
      let formatted = x

      if (x.length > 6) {
        formatted = `(${x.slice(0,2)}) ${x.slice(2,7)}-${x.slice(7,11)}`
      } else if (x.length > 2) {
        formatted = `(${x.slice(0,2)}) ${x.slice(2)}`
      } else if (x.length > 0) {
        formatted = `(${x}`
      }

      e.target.value = formatted
    })
  }
}
