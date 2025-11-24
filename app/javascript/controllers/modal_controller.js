import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  connect() {
    // nada aqui; modal será aberto por loadEdit ou turbo-frame
    this.setupTurboListener();
  }

  // Abre a modal para editar uma ordem
  loadEdit(event) {
    const orderId = event.currentTarget.dataset.modalOrderId;
    const url = `/orders/${orderId}/edit`;

    fetch(url)
      .then((res) => res.text())
      .then((html) => {
        this.element.innerHTML = html;
        this.initModal();
      });
  }

  // Inicializa o modal Bootstrap
  initModal() {
    // Remove backdrop antigo
    const oldBackdrop = document.querySelector(".modal-backdrop");
    if (oldBackdrop) oldBackdrop.remove();

    const modalEl = this.element.querySelector(".modal");
    if (modalEl) {
      this.bootstrapModal = new bootstrap.Modal(modalEl);
      this.bootstrapModal.show();

      // Desabilita botão Nova Ordem
      const btn = document.getElementById("nova-ordem-btn");
      if (btn) btn.disabled = true;

      // Quando modal for fechado manualmente
      modalEl.addEventListener("hidden.bs.modal", () => {
        this.cleanup();
      });
    }
  }

  // Fecha a modal e limpa backdrop
  cleanup() {
    const modalEl = this.element.querySelector(".modal");
    if (modalEl) modalEl.remove();

    document.querySelectorAll(".modal-backdrop").forEach((b) => b.remove());

    document.body.classList.remove("modal-open");
    document.body.style.removeProperty("overflow");
    document.body.style.removeProperty("padding-right");

    // Reativa botão Nova Ordem
    const btn = document.getElementById("nova-ordem-btn");
    if (btn) btn.disabled = false;
  }

  // Garante que após submit do Turbo o modal fecha e backdrop some
  setupTurboListener() {
    document.addEventListener("turbo:submit-end", (event) => {
      // Verifica se o submit aconteceu dentro deste controller
      if (this.element.contains(event.target)) {
        // Fecha modal e limpa backdrop
        this.cleanup();
      }
    });
  }
}