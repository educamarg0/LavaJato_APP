// app/javascript/controllers/order_form_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["service", "total"]

  connect() {
    this.calculateTotal()
  }

  calculateTotal() {
    let total = 0

    this.serviceTargets.forEach((checkbox) => {
      if (checkbox.checked) {
        total += parseFloat(checkbox.dataset.price)
      }
    })

    this.totalTarget.textContent = total.toFixed(2)
  }

  toggleService() {
    this.calculateTotal()
  }
}
