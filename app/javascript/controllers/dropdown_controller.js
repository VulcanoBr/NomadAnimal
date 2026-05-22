import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["menu"];

  // Abre e fecha o menu ao clicar no botão
  toggle(event) {
    event.preventDefault();
    event.stopPropagation();
    this.menuTarget.classList.toggle("hidden");
    this.menuTarget.classList.toggle("flex");
  }

  // Fecha o menu se o usuário clicar em qualquer outro lugar da tela
  hide(event) {
    if (this.element.contains(event.target)) return;
    this.menuTarget.classList.add("hidden");
    this.menuTarget.classList.remove("flex");
  }

  connect() {
    // Adiciona o evento global para fechar ao clicar fora
    window.addEventListener("click", this.hide.bind(this));
  }

  disconnect() {
    window.removeEventListener("click", this.hide.bind(this));
  }
}
