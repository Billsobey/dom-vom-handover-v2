import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="tariff-calculator"
export default class extends Controller {
  static targets = ["input"]
  
  validate(event) {
    const value = parseInt(this.inputTarget.value)
    
    if (value >= 0) {
      this.inputTarget.classList.remove('invalid')
      
      if (value < 72) {
        this.inputTarget.setAttribute('title', 'Below typical minimum requirements')
      } else if (value >= 72 && value < 104) {
        this.inputTarget.setAttribute('title', 'Foundation or lower entry courses')
      } else if (value >= 104 && value <= 120) {
        this.inputTarget.setAttribute('title', 'Standard entry range')
      } else if (value > 120) {
        this.inputTarget.setAttribute('title', 'Above standard entry requirements')
      }
    } else {
      this.inputTarget.classList.add('invalid')
    }
  }
  
  enforcePositive(event) {
    if (parseInt(this.inputTarget.value) < 0) {
      this.inputTarget.value = 0
    }
  }
}
