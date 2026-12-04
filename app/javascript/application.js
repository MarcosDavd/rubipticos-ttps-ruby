// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "chart.js"
import "controllers"
import * as bootstrap from "bootstrap"

document.addEventListener("click", (event) => {
  if (!(event.target instanceof Element)) return

  const button = event.target.closest("[data-toggle-password]")
  if (!button) return

  const input = document.getElementById(button.dataset.togglePassword)
  if (!(input instanceof HTMLInputElement)) return

  const showPassword = input.type === "password"
  input.type = showPassword ? "text" : "password"
  button.setAttribute("aria-label", showPassword ? "Ocultar contraseña" : "Mostrar contraseña")
  button.setAttribute("aria-pressed", String(showPassword))

  const icon = button.querySelector("i")
  icon.classList.toggle("bi-eye", !showPassword)
  icon.classList.toggle("bi-eye-slash", showPassword)
})
document.addEventListener("input", (event) => {
  if (!(event.target instanceof HTMLInputElement)) return

  const feedbackId = event.target.dataset.passwordLengthFeedback
  if (!feedbackId) return

  const feedback = document.getElementById(feedbackId)
  if (!feedback) return

  const length = Array.from(event.target.value).length
  const invalid = length > 0 && length < 6
  const valid = length >= 6

  event.target.classList.toggle("is-invalid", invalid)
  event.target.classList.toggle("is-valid", valid)
  feedback.classList.toggle("d-none", !invalid)

  if (invalid) {
    feedback.textContent = `Mínimo 6 caracteres (llevas ${length})`
  }
})

document.addEventListener("input", (event) => {
  if (!(event.target instanceof HTMLInputElement)) return
  if (!["user_password", "user_password_confirmation"].includes(event.target.id)) return

  const password = document.getElementById("user_password")
  const confirmation = document.getElementById("user_password_confirmation")
  const feedback = document.getElementById("password_confirmation_feedback")

  if (!(password instanceof HTMLInputElement)) return
  if (!(confirmation instanceof HTMLInputElement)) return
  if (!(feedback instanceof HTMLElement)) return

  const hasConfirmation = confirmation.value.length > 0
  feedback.classList.toggle("d-none", !hasConfirmation)

  if (!hasConfirmation) {
    confirmation.classList.remove("is-invalid", "is-valid")
    return
  }

  const matches = password.value === confirmation.value

  confirmation.classList.toggle("is-invalid", !matches)
  confirmation.classList.toggle("is-valid", matches)
  feedback.textContent = matches
    ? "Las contraseñas coinciden"
    : "Las contraseñas no coinciden"

  feedback.classList.toggle("text-success", matches)
  feedback.classList.toggle("text-danger", !matches)
})

document.addEventListener("input", (event) => {
  if (!(event.target instanceof HTMLInputElement)) return

  const feedbackId = event.target.dataset.emailFeedback
  if (!feedbackId) return

  const feedback = document.getElementById(feedbackId)
  if (!(feedback instanceof HTMLElement)) return

  const hasValue = event.target.value.length > 0
  const invalid = hasValue && event.target.validity.typeMismatch
  const valid = hasValue && event.target.validity.valid

  event.target.classList.toggle("is-invalid", invalid)
  event.target.classList.toggle("is-valid", valid)
  feedback.classList.toggle("d-none", !invalid)

  if (invalid) {
    feedback.textContent = "Formato de correo electrónico inválido"
  }
})
const updateSessionSubmit = () => {
  const email = document.getElementById("session_email")
  const password = document.getElementById("session_password")
  const submit = document.getElementById("session_submit")

  if (!(email instanceof HTMLInputElement)) return
  if (!(password instanceof HTMLInputElement)) return
  if (!(submit instanceof HTMLInputElement)) return

  submit.disabled = !(email.validity.valid && password.value.length > 0)
}

document.addEventListener("input", (event) => {
  if (!(event.target instanceof HTMLInputElement)) return
  if (!["session_email", "session_password"].includes(event.target.id)) return

  updateSessionSubmit()
})

document.addEventListener("turbo:load", updateSessionSubmit)
updateSessionSubmit()