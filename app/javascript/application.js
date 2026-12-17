// Entry point for the build script in your package.json
require("@rails/ujs").start();
import "@hotwired/turbo-rails";
import "./components/example_tabs";
import "./components/copy_button";

// Only offer bulk deletion when Turbo can prompt for confirmation.
document.addEventListener("turbo:load", () => {
  const form = document.querySelector("#favorites form[data-turbo-confirm]");
  if (form) form.hidden = false;
});
