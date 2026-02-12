import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="form-validation"
export default class extends Controller {
  static targets = ["input", "submit"]
  
  connect() {
    this.checkValidity()
  }
  
  validate(event) {
    this.checkValidity()
  }
  
  checkValidity() {
    const hasValue = this.inputTarget.value !== ''
    
    if (this.hasSubmitTarget) {
      this.submitTarget.disabled = !hasValue
      this.submitTarget.style.opacity = hasValue ? '1' : '0.5'
    }
    
    if (hasValue) {
      this.inputTarget.classList.add('has-value')
    } else {
      this.inputTarget.classList.remove('has-value')
    }
  }
}
