# JavaScript Features Guide

This document provides detailed usage instructions for the JavaScript interactivity features in the UoP DOM 2026 application.

## Overview

The application uses a hybrid approach:
- **Vanilla JavaScript** (`app/javascript/application.js`) for simple, global enhancements
- **Stimulus controllers** for more complex, reusable components

## Features

### 1. View Mode Toggle (DOM/VOM)

**Location:** Header (top-right corner)

**Features:**
- Toggles between DOM (Student View) and VOM (Agent View)
- Persists selection across page navigation using sessionStorage
- Visual feedback: White/blue (DOM) vs Orange (VOM)

**Usage in Views:**

```erb
<!-- Using vanilla JS (current implementation) -->
<%= link_to "Student View (DOM)", root_path(view: 'DOM'), 
    class: "view-btn #{'active-dom' if params[:view] != 'VOM'}" %>
    
<!-- Using Stimulus controller -->
<div data-controller="view-toggle">
  <%= link_to "Student View (DOM)", root_path(view: 'DOM'), 
      data: { 
        view_toggle_target: "button",
        view: "DOM",
        action: "click->view-toggle#toggle"
      },
      class: "view-btn" %>
</div>
```

**How It Works:**
- On click: Saves `viewMode` to sessionStorage
- On page load: Reads sessionStorage and applies correct styling
- Survives page refreshes and navigation

---

### 2. Tile Selector Highlighting

**Location:** Used in level_select, triage steps

**Features:**
- Highlights selected tile with blue border
- Removes selection from other tiles in the same group
- Visual feedback: Border + background color change

**Usage in Views:**

```erb
<!-- Vanilla JS approach (automatic) -->
<div class="tile-container">
  <%= button_to "Undergraduate", clearing_course_select_path(level: 'UG'), 
      method: :post, class: "tile-btn" %>
  <%= button_to "Postgraduate", clearing_course_select_path(level: 'PG'), 
      method: :post, class: "tile-btn" %>
</div>

<!-- Stimulus controller approach -->
<div data-controller="tile-selector">
  <button data-tile-selector-target="tile" 
          data-action="click->tile-selector#select"
          class="tile-btn">Option 1</button>
  <button data-tile-selector-target="tile" 
          data-action="click->tile-selector#select"
          class="tile-btn">Option 2</button>
</div>
```

**CSS Classes Applied:**
- `.selected` - Added to clicked tile
- Border: `3px solid var(--uop-blue)`
- Background: `rgba(0, 102, 204, 0.05)`

---

### 3. Form Validation Enhancements

**Location:** Course select dropdown

**Features:**
- Disables submit button when no selection made
- Visual feedback: Opacity change (0.5 when disabled)
- Automatic enable/disable on change

**Usage in Views:**

```erb
<!-- Vanilla JS approach (automatic for course_code select) -->
<%= f.select :course_code, options_for_select([...]), 
    {}, class: 'dropdown' %>
<%= f.submit 'Next', class: 'primary-btn' %>

<!-- Stimulus controller approach -->
<div data-controller="form-validation">
  <%= f.select :course_code, options_for_select([...]), 
      data: { 
        form_validation_target: "input",
        action: "change->form-validation#validate"
      },
      class: 'dropdown' %>
  <%= f.submit 'Next', 
      data: { form_validation_target: "submit" },
      class: 'primary-btn' %>
</div>
```

---

### 4. UCAS ID Formatter

**Location:** `clearing/ucas_lookup.html.erb`

**Features:**
- Accepts only numeric input (0-9)
- Limits to exactly 10 digits
- Visual feedback:
  - Green border + light green background when 10 digits entered
  - Red border when 1-9 digits entered
  - Neutral when empty

**Usage in Views:**

```erb
<!-- Vanilla JS approach (automatic for name="ucas_id") -->
<%= f.text_field :ucas_id, 
    class: 'input-big',
    placeholder: '1234567890',
    maxlength: 10,
    pattern: '[0-9]{10}' %>

<!-- Stimulus controller approach -->
<div data-controller="ucas-formatter">
  <%= f.text_field :ucas_id, 
      data: { 
        ucas_formatter_target: "input",
        action: "input->ucas-formatter#format keypress->ucas-formatter#preventNonNumeric"
      },
      class: 'input-big',
      placeholder: '1234567890' %>
</div>
```

**Validation:**
- `input` event: Filters non-numeric, limits to 10 chars
- `keypress` event: Prevents non-numeric key input
- Adds `.valid` or `.invalid` CSS classes

---

### 5. Tariff Calculator Helper

**Location:** `clearing/grade_input.html.erb`

**Features:**
- Prevents negative values
- Provides contextual tooltips based on tariff range:
  - **< 72:** "Below typical minimum requirements"
  - **72-103:** "Foundation or lower entry courses"
  - **104-120:** "Standard entry range"
  - **> 120:** "Above standard entry requirements"

**Usage in Views:**

```erb
<!-- Vanilla JS approach (automatic for name="grades") -->
<%= f.number_field :grades, 
    class: 'input-big',
    placeholder: '104',
    min: 0 %>

<!-- Stimulus controller approach -->
<div data-controller="tariff-calculator">
  <%= f.number_field :grades, 
      data: { 
        tariff_calculator_target: "input",
        action: "input->tariff-calculator#validate change->tariff-calculator#enforcePositive"
      },
      class: 'input-big',
      placeholder: '104' %>
</div>
```

**Behavior:**
- `input` event: Updates tooltip based on value
- `change` event: Resets negative values to 0

---

## Styling Reference

### CSS Classes Added by JavaScript

```css
/* Tile selection */
.tile.selected,
.tile-btn.selected {
  border: 3px solid var(--uop-blue);
  background-color: rgba(0, 102, 204, 0.05);
  transform: scale(1.02);
}

/* Input validation states */
input.valid {
  border-color: #10b981;
  background-color: #f0fdf4;
}

input.invalid {
  border-color: #ef4444;
}

input.has-value {
  background-color: #fafafa;
}

/* Disabled submit buttons */
input[type="submit"]:disabled {
  cursor: not-allowed;
  opacity: 0.5;
}
```

### View Mode Toggle Classes

```css
.view-btn.active-dom {
  background-color: var(--uop-white);
  color: var(--uop-blue);
  box-shadow: 0 1px 2px rgba(0,0,0,0.1);
}

.view-btn.active-vom {
  background-color: #f97316;
  color: white;
  box-shadow: 0 1px 2px rgba(0,0,0,0.1);
}
```

---

## Customization

### Changing Validation Rules

**UCAS ID Length:**

Edit `app/javascript/application.js` or `ucas_formatter_controller.js`:

```javascript
// Change from 10 to 12 digits
if (value.length > 12) {
  value = value.slice(0, 12);
}

if (value.length === 12) {
  // Valid state
}
```

**Tariff Ranges:**

Edit `app/javascript/application.js` or `tariff_calculator_controller.js`:

```javascript
if (value < 80) {
  this.setAttribute('title', 'Too low for standard entry')
} else if (value >= 80 && value < 96) {
  this.setAttribute('title', 'Foundation entry possible')
}
// ... etc
```

### Adding New Interactive Features

1. **For simple features:** Add to `app/javascript/application.js`
2. **For reusable components:** Create a new Stimulus controller

**Example: Adding a phone number formatter**

```javascript
// app/javascript/controllers/phone_formatter_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]
  
  format(event) {
    let value = this.inputTarget.value.replace(/\D/g, '')
    
    if (value.length > 11) {
      value = value.slice(0, 11)
    }
    
    // Format as 07712 345678
    if (value.length > 5) {
      value = value.slice(0, 5) + ' ' + value.slice(5)
    }
    
    this.inputTarget.value = value
  }
}
```

Use in view:

```erb
<div data-controller="phone-formatter">
  <%= f.text_field :phone, 
      data: { 
        phone_formatter_target: "input",
        action: "input->phone-formatter#format"
      } %>
</div>
```

---

## Troubleshooting

### JavaScript Not Loading

1. Check that `importmap.rb` exists in `config/`
2. Verify `<%= javascript_importmap_tags %>` is in `application.html.erb`
3. Check browser console for errors

### Stimulus Controller Not Working

1. Ensure controller name matches filename (snake_case)
2. Check data attributes: `data-controller="view-toggle"` matches `view_toggle_controller.js`
3. Verify targets are defined: `data-view-toggle-target="button"`

### View Mode Not Persisting

1. Check browser's sessionStorage (Developer Tools → Application → Session Storage)
2. Ensure JavaScript is executing (check console for errors)
3. Verify `initViewModeToggle()` is called in `DOMContentLoaded`

### Form Validation Not Working

1. Check that input has correct `name` attribute
2. Verify submit button exists on page
3. Check console for JavaScript errors

---

## Testing JavaScript Features

### Manual Testing Checklist

- [ ] View toggle persists across page navigation
- [ ] Tiles highlight on click
- [ ] Course select enables/disables submit button
- [ ] UCAS ID only accepts 10 digits
- [ ] UCAS ID turns green when complete
- [ ] Tariff input prevents negative numbers
- [ ] Tariff input shows helpful tooltips
- [ ] Form inputs show `.has-value` state after blur

### Browser Console Testing

```javascript
// Test sessionStorage
sessionStorage.setItem('viewMode', 'VOM')
sessionStorage.getItem('viewMode') // Should return 'VOM'

// Test UCAS formatter
document.querySelector('input[name="ucas_id"]').value = 'abc123'
// Should show only '123'

// Test tile selection
document.querySelector('.tile-btn').click()
// Should add 'selected' class
```

---

## Performance Notes

- Vanilla JS functions are executed once on `DOMContentLoaded`
- Stimulus controllers only initialize when their `data-controller` element appears in DOM
- SessionStorage operations are fast and don't impact page load time
- All JavaScript is loaded via importmap (no build step required in development)

---

**Last Updated:** February 2026  
**Rails Version:** 8.1.2  
**Stimulus Version:** 3.x
