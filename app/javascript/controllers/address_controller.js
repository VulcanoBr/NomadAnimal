import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "zipCode",
    "street",
    "number",
    "complement",
    "neighborhood",
    "city",
    "state",
    "error",
  ];

  fetchAddress() {
    const cep = this.zipCodeTarget.value.replace(/\D/g, "");

    if (cep.length !== 8) {
      this._handleError("CEP inválido");
      return;
    }

    this._clearError();

    fetch(`https://viacep.com.br/ws/${cep}/json/`)
      .then((response) => response.json())
      .then((data) => {
        if (data.erro) {
          this._handleError("CEP não encontrado");
          return;
        }

        this.streetTarget.value = data.logradouro || "";
        this.neighborhoodTarget.value = data.bairro || "";
        this.cityTarget.value = data.localidade || "";
        this.stateTarget.value = data.uf || "";
        this.complementTarget.value = "";
        this.numberTarget.value = "";
        // foco automático no número
        this.numberTarget.focus();
      })
      .catch(() => {
        this._handleError("Erro ao buscar CEP");
      });
  }

  _handleError(message) {
    this.errorTarget.textContent = message;
    this.errorTarget.classList.remove("hidden");
    this._clearAddressFields();
  }

  _clearError() {
    this.errorTarget.textContent = "";
    this.errorTarget.classList.add("hidden");
  }

  _clearAddressFields() {
    this.streetTarget.value = "";
    this.numberTarget.value = "";
    this.complementTarget.value = "";
    this.neighborhoodTarget.value = "";
    this.cityTarget.value = "";
    this.stateTarget.value = "";
  }
}
