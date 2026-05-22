import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["input", "error"];

  connect() {
    console.log("Cpf connected");
    this._applyMask();
  }

  validate() {
    const cpf = this._onlyNumbers(this.inputTarget.value);

    if (cpf.length < 11) {
      this._showError("CPF incompleto");
      return;
    }

    if (!this._isValidCPF(cpf)) {
      this._showError("CPF inválido");
      return;
    }

    this._clearError();
  }

  _applyMask() {
    this.inputTarget.addEventListener("input", () => {
      let value = this._onlyNumbers(this.inputTarget.value);

      value = value
        .replace(/^(\d{3})(\d)/, "$1.$2")
        .replace(/^(\d{3})\.(\d{3})(\d)/, "$1.$2.$3")
        .replace(/\.(\d{3})(\d)/, ".$1-$2");

      this.inputTarget.value = value;
    });
  }

  _isValidCPF(cpf) {
    if (/^(\d)\1{10}$/.test(cpf)) return false;

    let sum = 0;
    for (let i = 0; i < 9; i++) {
      sum += parseInt(cpf.charAt(i)) * (10 - i);
    }

    let firstDigit = (sum * 10) % 11;
    firstDigit = firstDigit === 10 ? 0 : firstDigit;
    if (firstDigit !== parseInt(cpf.charAt(9))) return false;

    sum = 0;
    for (let i = 0; i < 10; i++) {
      sum += parseInt(cpf.charAt(i)) * (11 - i);
    }

    let secondDigit = (sum * 10) % 11;
    secondDigit = secondDigit === 10 ? 0 : secondDigit;

    return secondDigit === parseInt(cpf.charAt(10));
  }

  _onlyNumbers(value) {
    return value.replace(/\D/g, "");
  }

  _showError(message) {
    this.errorTarget.textContent = message;
    this.errorTarget.classList.remove("hidden");
    this.inputTarget.classList.add("border-red-500");
  }

  _clearError() {
    this.errorTarget.textContent = "";
    this.errorTarget.classList.add("hidden");
    this.inputTarget.classList.remove("border-red-500");
  }
}
