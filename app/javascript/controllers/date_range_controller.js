import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["from", "to"]

  connect() {
    this.update()
  }

  update() {
    const from = this.fromTarget.value

    if (from) {
      this.toTarget.min = from
      if (this.toTarget.value && this.toTarget.value < from) {
        this.toTarget.value = from
      }
    } else {
      this.toTarget.removeAttribute("min")
    }
  }
}
