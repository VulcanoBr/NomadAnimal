// Entry point for the build script in your package.json
import "@hotwired/turbo-rails";
import "./controllers";

// 1. Configura o método de confirmação customizado do Turbo
// Configuração do método de confirmação customizado do Turbo
Turbo.config.forms.confirm = (message, element) => {
  const dialog = document.getElementById("turbo-confirm");
  const messageElement = document.getElementById("turbo-confirm-message");

  if (!dialog) {
    console.error("Elemento #turbo-confirm não encontrado no DOM!");
    return confirm(message); // Fallback para o confirm padrão do navegador se o seu modal sumir
  }

  // Define a mensagem
  messageElement.textContent = message;

  // Limpa o returnValue anterior para evitar que ele "lembre" da última decisão
  dialog.returnValue = "";

  // Abre o modal
  dialog.showModal();

  return new Promise((resolve) => {
    // Escuta o evento de fechamento do dialog (disparado pelo form method="dialog")
    dialog.addEventListener(
      "close",
      () => {
        const confirmed = dialog.returnValue === "confirm";
        console.log("Turbo Confirm Decisão:", confirmed);
        resolve(confirmed);
      },
      { once: true },
    );
  });
};
