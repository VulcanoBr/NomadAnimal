import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["customerSelect", "petSelect"];

  connect() {
    console.log("Pet select connected");
  }

  filterPets() {
    const customerId = this.customerSelectTarget.value;
    console.log("Customer =", customerId);
    const petSelect = this.petSelectTarget;

    if (!customerId) {
      petSelect.innerHTML =
        '<option value="">Selecione o Cliente primeiro </option>';
      petSelect.disabled = true;
      return;
    }

    // URL ALTERADA: Removido o /admin para usar o endpoint compartilhado
    fetch(`/customers/${customerId}/pets`)
      .then((response) => {
        if (!response.ok) throw new Error("Erro na requisição");
        return response.json();
      })
      .then((pets) => {
        petSelect.disabled = false;
        petSelect.innerHTML = '<option value="">Selecione o Pet</option>';

        pets.forEach((pet) => {
          const option = document.createElement("option");
          option.value = pet.id;
          option.text = pet.name;
          petSelect.appendChild(option);
        });
      })
      .catch((error) => {
        console.error("Erro:", error);
        alert("Erro ao carregar pets. Certifique-se de estar logado.");
      });
  }
}
