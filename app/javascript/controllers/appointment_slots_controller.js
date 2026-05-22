import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "date",
    "service",
    "slotsWrapper",
    "slotsContainer",
    "startsAt",
    "serviceInfo",
    "serviceDuration",
    "servicePrice",
    "petWarning",
    "petSelect",
  ];

  static values = {
    currentStartsAt: String,
  };

  connect() {
    console.log("Appointment Slots connected");
    this.resetSlots();

    if (this.hasCurrentStartsAtValue) {
      this.renderCurrentSlot();
    }
  }

  renderCurrentSlot() {
    const startsAt = new Date(this.currentStartsAtValue);
    if (isNaN(startsAt)) return;

    const timeLabel = startsAt.toLocaleTimeString("pt-BR", {
      hour: "2-digit",
      minute: "2-digit",
    });

    this.slotsWrapperTarget.classList.remove("hidden");

    const button = document.createElement("button");
    button.type = "button";
    button.textContent = timeLabel;
    button.dataset.startsAt = this.currentStartsAtValue;

    button.className =
      "py-3 rounded-xl border border-indigo-600 bg-indigo-600 text-white font-bold";

    this.slotsContainerTarget.appendChild(button);
    this.startsAtTarget.value = this.currentStartsAtValue;
  }

  petSelected() {
    return !!this.selectedPetId;
  }

  petChanged() {
    this.hidePetWarning();
    this.resetSlots();
    this.recalculateSlots();
  }

  recalculateSlots() {
    if (!this.petSelected()) {
      this.showPetWarning();
      return;
    }

    if (!this.dateTarget.value || !this.serviceTarget.value) return;

    this.loadSlots();
  }

  showPetWarning() {
    this.petWarningTarget.classList.remove("hidden");
  }

  hidePetWarning() {
    this.petWarningTarget.classList.add("hidden");
  }

  get selectedPetId() {
    if (this.hasPetSelectTarget) {
      return this.petSelectTarget.value || null;
    }

    const radio = document.querySelector(
      "input[name='appointment[pet_id]']:checked",
    );

    return radio ? radio.value : null;
  }

  serviceChanged() {
    const selected = this.serviceTarget.selectedOptions[0];
    if (!selected || !selected.value) return;

    if (!this.petSelected()) {
      this.showPetWarning();
      return;
    }

    const service = JSON.parse(selected.dataset.service);

    this.serviceDurationTarget.textContent = service.duration_minutes;
    this.servicePriceTarget.textContent = service.price;
    this.serviceInfoTarget.classList.remove("hidden");

    this.hidePetWarning();
    this.resetSlots();
    this.recalculateSlots();
  }

  dateChanged() {
    if (!this.petSelected()) {
      this.showPetWarning();
      return;
    }

    this.hidePetWarning();
    this.resetSlots();
    this.recalculateSlots();
  }

  resetSlots() {
    this.startsAtTarget.value = "";
    this.slotsContainerTarget.innerHTML = "";
    this.slotsWrapperTarget.classList.add("hidden");
  }

  loadSlots() {
    if (!this.dateTarget.value || !this.serviceTarget.value) return;

    const petId = this.selectedPetId;
    if (!petId) return;

    const params = new URLSearchParams({
      date: this.dateTarget.value,
      service_id: this.serviceTarget.value,
      pet_id: petId,
    });

    fetch(`/appointments/available_slots?${params}`, {
      headers: { Accept: "application/json" },
    })
      .then((response) => {
        if (!response.ok) throw new Error(`HTTP error ${response.status}`);
        return response.json();
      })
      .then((slots) => this.renderSlots(slots))
      .catch((error) => {
        console.error("Erro ao carregar horários:", error);
        this.resetSlots();
      });
  }

  renderSlots(slots) {
    this.slotsWrapperTarget.classList.remove("hidden");

    if (slots.length === 0) {
      this.slotsContainerTarget.innerHTML = `
        <p class="col-span-full text-sm font-bold text-slate-400 text-center">
          Nenhum horário disponível
        </p>
      `;
      return;
    }

    slots.forEach((slot) => {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = slot.time;
      button.dataset.startsAt = slot.starts_at;

      button.className =
        "py-3 rounded-xl border border-slate-200 font-bold text-slate-700 hover:bg-indigo-600 hover:text-white transition";

      button.addEventListener("click", () => this.selectSlot(button));
      this.slotsContainerTarget.appendChild(button);
    });
  }

  selectSlot(button) {
    this.startsAtTarget.value = button.dataset.startsAt;

    this.slotsContainerTarget
      .querySelectorAll("button")
      .forEach((btn) => btn.classList.remove("bg-indigo-600", "text-white"));

    button.classList.add("bg-indigo-600", "text-white");
  }
}
