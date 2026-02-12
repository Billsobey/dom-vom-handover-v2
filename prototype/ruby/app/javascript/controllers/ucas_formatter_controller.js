import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="ucas-formatter"
export default class extends Controller {
  static targets = ["input"]
  
  format(event) {
    const input = event.currentTarget
    let value = input.value.replace(/\D/g, '')
    
    if (value.length > 10) {
      value = value.slice(0, 10)
    }
    
    input.value = value
    
    if (value.length === 10) {
      input.classList.add('valid')
      input.classList.remove('invalid')
    } else if (value.length > 0) {
      input.classList.add('invalid')
      input.classList.remove('valid')
    } else {
      input.classList.remove('valid', 'invalid')
    }
  }
  
  preventNonNumeric(event) {
    const allowedKeys = ['Backspace', 'Delete', 'Tab', 'Escape', 'Enter',
                         'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown',
                         'Home', 'End'];
    
    if (!allowedKeys.includes(event.key) && !/[0-9]/.test(event.key)) {
      event.preventDefault();
    }
  }
}
