import "@hotwired/turbo-rails"

// DOM/VOM View Mode Toggle with Session Storage
document.addEventListener('turbo:load', () => {
  initViewModeToggle();
  initTileSelectors();
  initFormValidation();
  initUcasFormatter();
  initUcasLookupSearchButton();
  initTariffCalculator();
  initTariffHelper();
});

// View Mode Toggle (DOM/VOM)
function initViewModeToggle() {
  const viewButtons = document.querySelectorAll('.view-btn');

  // The active state is rendered server-side (Rails session).
  // Keep sessionStorage only as a convenience for the user; do not override classes.
  viewButtons.forEach(button => {
    const href = button.getAttribute('href');
    const isVOM = href && href.includes('view=VOM');
    const currentView = isVOM ? 'VOM' : 'DOM';

    // Save state on click
    button.addEventListener('click', () => {
      sessionStorage.setItem('viewMode', currentView);
    });
  });
}

// Tile Selector Highlighting
function initTileSelectors() {
  const tiles = document.querySelectorAll('.tile, .tile-btn');
  
  tiles.forEach(tile => {
    tile.addEventListener('click', function(e) {
      // If it's a button that submits a form, let it proceed
      if (this.tagName === 'BUTTON' && this.type === 'submit') {
        return;
      }
      
      // For clickable tiles, add selected state
      const container = this.closest('.tile-container, form');
      if (container) {
        container.querySelectorAll('.tile, .tile-btn').forEach(t => {
          t.classList.remove('selected');
        });
      }
      this.classList.add('selected');
    });
  });
}

// Form Validation Enhancements
function initFormValidation() {
  // Course selector - mirror prototype behaviour:
  // - Enable "Next" only when a non-excluded course is selected.
  // - Auto-continue immediately for excluded courses (Pharmacy/Medicine/Dentistry).
  const courseSelect = document.querySelector(
    'select[name="course_code"], select[name$="[course_code]"]',
  );
  if (courseSelect) {
    const form = courseSelect.closest('form');
    const submitButtons = form
      ? form.querySelectorAll('input[type="submit"], button[type="submit"]')
      : [];

    const excluded = new Set(['M102', 'A100', 'A206']);

    const update = () => {
      const selected = (courseSelect.value || '').toUpperCase();
      const isExcluded = excluded.has(selected);
      const isValid = selected !== '' && !isExcluded;

      submitButtons.forEach((btn) => {
        // Only gate the intended "Next" control on the course screen.
        // Avoid breaking other submit buttons on the page.
        const isCourseNext =
          btn.dataset.courseNext === 'true' ||
          btn.getAttribute('data-course-next') === 'true' ||
          (btn.value || '').toLowerCase() === 'next' ||
          (btn.textContent || '').trim().toLowerCase() === 'next';
        if (!isCourseNext) return;

        btn.disabled = !isValid;
        btn.style.opacity = isValid ? '1' : '0.5';
      });

      if (isExcluded && form) {
        // Redirect to the exit page via the normal server flow.
        if (typeof form.requestSubmit === 'function') form.requestSubmit();
        else form.submit();
      }
    };

    update();
    courseSelect.addEventListener('change', update);
  }
  
  // Add visual feedback for form fields
  const formInputs = document.querySelectorAll('input[type="text"], input[type="number"], select');
  formInputs.forEach(input => {
    input.addEventListener('blur', function() {
      if (this.value) {
        this.classList.add('has-value');
      } else {
        this.classList.remove('has-value');
      }
    });
    
    // Check initial state
    if (input.value) {
      input.classList.add('has-value');
    }
  });
}

// UCAS ID Formatter (10 digits)
function initUcasFormatter() {
  const ucasInput = document.querySelector('input[name="ucas_id"]');
  
  if (ucasInput) {
    ucasInput.addEventListener('input', function(e) {
      // Remove non-digits
      let value = this.value.replace(/\D/g, '');
      
      // Limit to 10 digits
      if (value.length > 10) {
        value = value.slice(0, 10);
      }
      
      this.value = value;
      
      // Visual feedback for valid length
      if (value.length === 10) {
        this.classList.add('valid');
        this.classList.remove('invalid');
      } else if (value.length > 0) {
        this.classList.add('invalid');
        this.classList.remove('valid');
      } else {
        this.classList.remove('valid', 'invalid');
      }
    });
    
    // Prevent non-numeric input (allow navigation keys for accessibility)
    ucasInput.addEventListener('keypress', function(e) {
      const allowedKeys = ['Backspace', 'Delete', 'Tab', 'Escape', 'Enter', 
                           'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown',
                           'Home', 'End'];
      
      if (!allowedKeys.includes(e.key) && !/[0-9]/.test(e.key)) {
        e.preventDefault();
      }
    });
  }
}

// UCAS Lookup: enable Search only when the UCAS ID is 10 digits.
function initUcasLookupSearchButton() {
  const form = document.querySelector('.details-lookup-form');
  if (!form) return;

  if (form.dataset.initialized === 'true') return;
  form.dataset.initialized = 'true';

  const input = form.querySelector('input[name="ucas_id"]');
  const btn = form.querySelector('input[type="submit"], button[type="submit"]');
  if (!input || !btn) return;

  const update = () => {
    const value = (input.value || '').replace(/\D/g, '');
    btn.disabled = value.length !== 10;
  };

  update();
  input.addEventListener('input', update);
}

// Tariff Calculator Helper
function initTariffCalculator() {
  const tariffInput = document.querySelector('input[name="grades"]');
  
  if (tariffInput) {
    tariffInput.addEventListener('input', function() {
      const value = parseInt(this.value);
      
      // Visual feedback for common tariff ranges
      if (value >= 0) {
        this.classList.remove('invalid');
        
        // Optional: Show range hints
        if (value < 72) {
          this.setAttribute('title', 'Below typical minimum requirements');
        } else if (value >= 72 && value < 104) {
          this.setAttribute('title', 'Foundation or lower entry courses');
        } else if (value >= 104 && value <= 120) {
          this.setAttribute('title', 'Standard entry range');
        } else if (value > 120) {
          this.setAttribute('title', 'Above standard entry requirements');
        }
      } else {
        this.classList.add('invalid');
      }
    });
    
    // Prevent negative values
    tariffInput.addEventListener('change', function() {
      if (parseInt(this.value) < 0) {
        this.value = 0;
      }
    });
  }
}

function initTariffHelper() {
  const TARIFF_DATA = {
    'A-Level': { 'A*': 56, 'A': 48, 'B': 40, 'C': 32, 'D': 24, 'E': 16 },
    'BTEC Ext. Diploma': {
      'D*D*D*': 168, 'D*D*D': 160, 'D*DD': 152, 'DDD': 144,
      'DDM': 128, 'DMM': 112, 'MMM': 96, 'MMP': 80, 'MPP': 64, 'PPP': 48
    }
  };

  document.querySelectorAll('[data-tariff-helper]').forEach((root) => {
    if (root.dataset.initialized === 'true') return;
    root.dataset.initialized = 'true';

    const trigger = root.querySelector('[data-tariff-helper-trigger]');
    const panel = root.querySelector('[data-tariff-helper-panel]');
    const closeBtn = root.querySelector('[data-tariff-helper-close]');
    const typeSelect = root.querySelector('[data-tariff-helper-type]');
    const gradeSelect = root.querySelector('[data-tariff-helper-grade]');
    const addBtn = root.querySelector('[data-tariff-helper-add]');
    const results = root.querySelector('[data-tariff-helper-results]');
    const list = root.querySelector('[data-tariff-helper-list]');
    const total = root.querySelector('[data-tariff-helper-total]');

    if (!trigger || !panel || !closeBtn || !typeSelect || !gradeSelect || !addBtn || !results || !list || !total) return;

    const items = [];

    const open = () => {
      panel.hidden = false;
      trigger.hidden = true;
    };

    const close = () => {
      panel.hidden = true;
      trigger.hidden = false;
    };

    const populateGrades = () => {
      const type = typeSelect.value;
      const grades = Object.keys(TARIFF_DATA[type] || {});
      gradeSelect.innerHTML = `<option value=\"\">Select Grade...</option>`;
      grades.forEach((g) => {
        const pts = TARIFF_DATA[type][g];
        const opt = document.createElement('option');
        opt.value = g;
        opt.textContent = `${g} (${pts})`;
        gradeSelect.appendChild(opt);
      });
    };

    const updateAddState = () => {
      addBtn.disabled = gradeSelect.value === '';
    };

    const render = () => {
      if (items.length === 0) {
        results.hidden = true;
        list.innerHTML = '';
        total.textContent = '0';
        return;
      }

      results.hidden = false;
      list.innerHTML = '';

      items.forEach((item, idx) => {
        const li = document.createElement('li');
        li.className = 'tariff-item';

        const left = document.createElement('span');
        left.textContent = `${item.type} (${item.grade})`;

        const right = document.createElement('div');
        right.style.display = 'flex';
        right.style.alignItems = 'center';
        right.style.gap = '8px';

        const pts = document.createElement('strong');
        pts.textContent = String(item.points);

        const remove = document.createElement('button');
        remove.type = 'button';
        remove.className = 'tariff-remove-btn';
        remove.dataset.removeIndex = String(idx);
        remove.textContent = '×';

        right.appendChild(pts);
        right.appendChild(remove);

        li.appendChild(left);
        li.appendChild(right);
        list.appendChild(li);
      });

      const sum = items.reduce((acc, item) => acc + item.points, 0);
      total.textContent = String(sum);
    };

    const addItem = () => {
      if (!gradeSelect.value) return;
      const type = typeSelect.value;
      const grade = gradeSelect.value;
      const points = TARIFF_DATA[type][grade];
      items.push({ type, grade, points });
      gradeSelect.value = '';
      updateAddState();
      render();
    };

    trigger.addEventListener('click', open);
    closeBtn.addEventListener('click', close);
    typeSelect.addEventListener('change', () => {
      populateGrades();
      updateAddState();
    });
    gradeSelect.addEventListener('change', updateAddState);
    addBtn.addEventListener('click', addItem);
    list.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-remove-index]');
      if (!btn) return;
      const idx = parseInt(btn.dataset.removeIndex, 10);
      if (Number.isNaN(idx)) return;
      items.splice(idx, 1);
      render();
    });

    populateGrades();
    updateAddState();
    render();
  });
}

// Add CSS for validation states
const style = document.createElement('style');
style.textContent = `
  .tile.selected,
  .tile-btn.selected {
    border: 3px solid var(--uop-blue, #0066cc);
    background-color: rgba(0, 102, 204, 0.05);
    transform: scale(1.02);
  }
  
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
  
  input[type="submit"]:disabled {
    cursor: not-allowed;
    opacity: 0.5;
  }
`;
document.head.appendChild(style);
