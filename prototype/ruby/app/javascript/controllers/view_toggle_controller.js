import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="view-toggle"
export default class extends Controller {
  static targets = ["button"]
  
  connect() {
    this.restoreViewMode()
  }
  
  toggle(event) {
    const viewMode = event.currentTarget.dataset.view
    sessionStorage.setItem('viewMode', viewMode)
  }
  
  restoreViewMode() {
    const savedView = sessionStorage.getItem('viewMode') || 'DOM'
    
    this.buttonTargets.forEach(button => {
      const viewMode = button.dataset.view
      if (viewMode === savedView) {
        if (savedView === 'VOM') {
          button.classList.add('active-vom')
          button.classList.remove('active-dom')
        } else {
          button.classList.add('active-dom')
          button.classList.remove('active-vom')
        }
      }
    })
  }
}
