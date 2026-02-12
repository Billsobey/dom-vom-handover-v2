import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="tile-selector"
export default class extends Controller {
  static targets = ["tile"]
  
  select(event) {
    // Remove selected class from all tiles
    this.tileTargets.forEach(tile => {
      tile.classList.remove('selected')
    })
    
    // Add selected class to clicked tile
    event.currentTarget.classList.add('selected')
  }
}
