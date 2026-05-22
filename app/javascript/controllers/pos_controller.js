import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "itemsContainer",
    "template",
    "subtotalDisplay",
    "totalDisplay",
    "discountInput",
    "itemSelect",
    "submitButton",
  ];

  connect() {
    this.toggleSubmitButton();
  }

  toggleSubmitButton() {
    const validItems = Array.from(
      this.itemsContainerTarget.querySelectorAll(".item-row"),
    ).filter((row) => {
      const select = row.querySelector(".item-selector");
      return select && select.value && select.value !== "";
    });

    const hasValidItems = validItems.length > 0;

    this.submitButtonTarget.classList.toggle("hidden", !hasValidItems);
  }

  addItem(event) {
    event.preventDefault();
    let content = this.templateTarget.innerHTML.replace(
      /NEW_RECORD/g,
      new Date().getTime(),
    );
    this.itemsContainerTarget.insertAdjacentHTML("beforeend", content);
    this.toggleSubmitButton();
  }

  updatePrice(event) {
    const select = event.target;
    const row = select.closest(".item-row");
    const option = select.options[select.selectedIndex];

    const price = option.dataset.price;
    const type = option.dataset.type;
    const itemId = select.value;

    if (!price) return;

    // 1. Verificar se este item já existe em OUTRA linha
    const existingRows = Array.from(
      this.itemsContainerTarget.querySelectorAll(".item-row"),
    );
    const duplicateRow = existingRows.find((r) => {
      const rSelect = r.querySelector(".item-selector");
      // Compara se o ID é o mesmo e se não é a própria linha que estamos editando
      return r !== row && rSelect.value === itemId;
    });

    if (duplicateRow) {
      // 2. Se for duplicado: Acumula a quantidade na linha antiga
      const currentQty = parseInt(row.querySelector(".qty-input").value || 1);
      const existingQtyInput = duplicateRow.querySelector(".qty-input");
      existingQtyInput.value = parseInt(existingQtyInput.value) + currentQty;

      // 3. Remove a linha atual (a nova que seria duplicada)
      row.remove();

      // Animação visual na linha que acumulou
      duplicateRow.classList.add("ring-2", "ring-indigo-500", "duration-500");
      setTimeout(
        () => duplicateRow.classList.remove("ring-2", "ring-indigo-500"),
        1000,
      );
    } else {
      // 4. Se não for duplicado: Apenas atualiza preço e tipo na linha atual
      row.querySelector(".price-input").value = price;
      row.querySelector(".item-type-input").value = type;
    }

    this.calculate();
    this.toggleSubmitButton();
  }

  removeItem(event) {
    event.preventDefault();
    event.target.closest(".item-row").remove();
    this.calculate();
    this.toggleSubmitButton();
  }

  calculate() {
    let subtotal = 0;
    this.itemsContainerTarget.querySelectorAll(".item-row").forEach((row) => {
      const price = parseFloat(row.querySelector(".price-input")?.value || 0);
      const qty = parseFloat(row.querySelector(".qty-input")?.value || 0);
      subtotal += price * qty;
    });

    const discount = parseFloat(this.discountInputTarget.value || 0);
    const total = subtotal - discount;

    this.subtotalDisplayTarget.innerText = new Intl.NumberFormat("pt-BR", {
      style: "currency",
      currency: "BRL",
    }).format(subtotal);
    this.totalDisplayTarget.innerText = new Intl.NumberFormat("pt-BR", {
      style: "currency",
      currency: "BRL",
    }).format(total);
  }
}
