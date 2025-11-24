import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "total"]

  connect() {
    this.updateTotal()
  }

  updateTotal() {
    let total = 0
    this.checkboxTargets.forEach(cb => {
      if (cb.checked) {
        total += parseFloat(cb.dataset.price)
      }
    })
    this.totalTarget.textContent = `R$ ${total.toFixed(2)}`
  }
}
