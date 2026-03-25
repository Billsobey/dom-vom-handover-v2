import "@hotwired/turbo-rails"

let initializedBody = null;

function initializePage() {
  if (!document.body || document.body === initializedBody) return;
  initializedBody = document.body;

  syncHeaderOffset();
  initScreenIdClipboard();
  initViewModeToggle();
  initTileSelectors();
  initCourseSearch();
  initFormValidation();
  initUcasAvailabilityToggle();
  initVerificationModeToggle();
  initEmailVerificationCodeInput();
  initUcasFormatter();
  initUcasLookupSearchButton();
  initTariffCalculator();
  initFoundationAlternativePicker();
  initTariffHelper();
}

// DOM/VOM View Mode Toggle with Session Storage
document.addEventListener('DOMContentLoaded', initializePage);
document.addEventListener('turbo:load', initializePage);

let headerOffsetBound = false;

function syncHeaderOffset() {
  const header = document.querySelector('.site-header');
  if (!header) return;

  document.body.style.setProperty('--site-header-offset', `${header.offsetHeight}px`);

  if (!headerOffsetBound) {
    window.addEventListener('resize', syncHeaderOffset);
    headerOffsetBound = true;
  }
}

function initScreenIdClipboard() {
  const badges = document.querySelectorAll('[data-screen-id-copy]');
  badges.forEach((badge) => {
    if (badge.dataset.copyInitialized === 'true') return;
    badge.dataset.copyInitialized = 'true';

    const handleCopy = async () => {
      const value = badge.dataset.screenIdCopy || '';
      if (!value) return;

      const copied = await copyTextToClipboard(value);
      badge.classList.toggle('is-copied', copied);
      badge.textContent = copied ? 'Copied' : 'Copy failed';

      window.setTimeout(() => {
        badge.classList.remove('is-copied');
        badge.textContent = value;
      }, 1000);
    };

    badge.addEventListener('click', handleCopy);
    badge.addEventListener('keydown', (event) => {
      if (event.key !== 'Enter' && event.key !== ' ') return;
      event.preventDefault();
      handleCopy();
    });
  });
}

async function copyTextToClipboard(text) {
  if (navigator.clipboard && window.isSecureContext) {
    try {
      await navigator.clipboard.writeText(text);
      return true;
    } catch (error) {
      // Fall back to execCommand copy.
    }
  }

  const textarea = document.createElement('textarea');
  textarea.value = text;
  textarea.setAttribute('readonly', '');
  textarea.style.position = 'absolute';
  textarea.style.left = '-9999px';
  document.body.appendChild(textarea);

  const selection = document.getSelection();
  const savedRange =
    selection && selection.rangeCount > 0 ? selection.getRangeAt(0) : null;

  textarea.select();
  textarea.setSelectionRange(0, textarea.value.length);

  let copied = false;
  try {
    copied = document.execCommand('copy');
  } catch (error) {
    copied = false;
  }

  document.body.removeChild(textarea);

  if (savedRange && selection) {
    selection.removeAllRanges();
    selection.addRange(savedRange);
  }

  return copied;
}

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

function initCourseSearch() {
  const searchRoot = document.querySelector('[data-course-search]');
  if (!searchRoot || searchRoot.dataset.initialized === 'true') return;
  searchRoot.dataset.initialized = 'true';

  const form = searchRoot.closest('form');
  const trigger = searchRoot.querySelector('[data-course-search-trigger]');
  const display = searchRoot.querySelector('[data-course-search-display]');
  const panel = searchRoot.querySelector('[data-course-search-panel]');
  const input = searchRoot.querySelector('[data-course-search-input]');
  const collapse = searchRoot.querySelector('[data-course-search-collapse]');
  const hiddenInput = form ? form.querySelector('[data-course-search-hidden]') : null;
  const empty = searchRoot.querySelector('[data-course-search-empty]');
  const options = Array.from(searchRoot.querySelectorAll('[data-course-search-option]'));

  if (!form || !trigger || !display || !panel || !input || !collapse || !hiddenInput) return;

  const setExpanded = (expanded) => {
    panel.hidden = !expanded;
    trigger.hidden = expanded;
    trigger.setAttribute('aria-expanded', String(expanded));

    if (expanded) {
      input.focus();
      input.select();
    } else {
      input.value = '';
      filterOptions('');
      trigger.focus();
    }
  };

  const updateDisplay = () => {
    const selected = options.find((option) => option.dataset.courseCode === hiddenInput.value);
    if (selected) {
      display.textContent = selected.dataset.courseLabel || selected.textContent.trim();
      display.classList.remove('journey-course-search__display--placeholder');
    } else {
      display.textContent = 'Select a course';
      display.classList.add('journey-course-search__display--placeholder');
    }
  };

  const updateSelectedState = () => {
    options.forEach((option) => {
      const selected = option.dataset.courseCode === hiddenInput.value;
      option.setAttribute('aria-selected', String(selected));
    });
  };

  const filterOptions = (query) => {
    const normalized = query.trim().toLowerCase();
    let visibleCount = 0;

    options.forEach((option) => {
      const haystack = `${option.dataset.courseLabel || ''} ${option.dataset.courseName || ''}`.toLowerCase();
      const visible = normalized === '' || haystack.includes(normalized);
      option.hidden = !visible;
      if (visible) visibleCount += 1;
    });

    if (empty) empty.hidden = visibleCount > 0;
  };

  const selectOption = (option) => {
    hiddenInput.value = option.dataset.courseCode || '';
    hiddenInput.dispatchEvent(new Event('input', { bubbles: true }));
    hiddenInput.dispatchEvent(new Event('change', { bubbles: true }));
    updateSelectedState();
    updateDisplay();
    input.value = '';
    filterOptions('');
    setExpanded(false);
  };

  trigger.addEventListener('click', () => setExpanded(true));
  collapse.addEventListener('click', () => setExpanded(false));
  input.addEventListener('input', () => filterOptions(input.value));

  input.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
      event.preventDefault();
      setExpanded(false);
    }
  });

  options.forEach((option) => {
    option.addEventListener('click', () => selectOption(option));
  });

  document.addEventListener('click', (event) => {
    if (!searchRoot.contains(event.target)) setExpanded(false);
  });

  updateSelectedState();
  updateDisplay();
  filterOptions('');
  setExpanded(false);
}

// Form Validation Enhancements
function initFormValidation() {
  // Course selector - keep progression consistent:
  // - Require a course selection before enabling "Next" in fallback select UIs.
  // - Never auto-submit on course selection; progression happens on "Next".
  const courseField = document.querySelector(
    '[data-course-search-hidden], select[name="course_code"], select[name$="[course_code]"]',
  );
  if (courseField) {
    const form = courseField.closest('form');
    const submitButtons = form
      ? form.querySelectorAll('input[type="submit"], button[type="submit"]')
      : [];
    const useSearchPicker = courseField.hasAttribute('data-course-search-hidden');

    const update = () => {
      const selected = (courseField.value || '').toUpperCase();
      const isValid = selected !== '';

      if (!useSearchPicker) {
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
      }

    };

    update();
    courseField.addEventListener('change', update);
    courseField.addEventListener('input', update);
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

// UCAS availability toggle: reveal input only when "yes" is selected.
function initUcasAvailabilityToggle() {
  const forms = document.querySelectorAll('[data-ucas-availability-form]');
  if (forms.length === 0) return;

  forms.forEach((form) => {
    if (form.dataset.availabilityInitialized === 'true') return;
    form.dataset.availabilityInitialized = 'true';

    const options = form.querySelectorAll('input[name="has_ucas_number"]');
    const panel = form.querySelector('[data-ucas-input-panel]');
    const detailInputs = panel ? panel.querySelectorAll('input[name="ucas_id"], input[name="date_of_birth"]') : [];
    if (options.length === 0 || !panel) return;

    const update = () => {
      const selected = form.querySelector('input[name="has_ucas_number"]:checked');
      const showInput = selected && selected.value === 'yes';

      panel.hidden = !showInput;
      panel.setAttribute('aria-hidden', String(!showInput));
      detailInputs.forEach((input) => {
        input.disabled = !showInput;
      });

      if (!showInput) {
        detailInputs.forEach((input) => input.classList.remove('valid', 'invalid'));
      }
    };

    options.forEach((option) => option.addEventListener('change', update));
    update();
  });
}

// Verification mode toggle: only one details panel should be visible at a time.
function initVerificationModeToggle() {
  const forms = document.querySelectorAll('[data-verification-mode-form]');
  if (forms.length === 0) return;

  forms.forEach((form) => {
    if (form.dataset.verificationModeInitialized === 'true') return;
    form.dataset.verificationModeInitialized = 'true';

    const options = form.querySelectorAll('input[name="verification_mode"]');
    const panels = Array.from(form.querySelectorAll('[data-verification-details-panel]'));
    if (options.length === 0 || panels.length === 0) return;

    const update = () => {
      const selected = form.querySelector('input[name="verification_mode"]:checked');
      const selectedMode = selected ? selected.value : null;

      panels.forEach((panel) => {
        const showPanel = panel.dataset.verificationDetailsPanel === selectedMode;
        panel.hidden = !showPanel;
        panel.setAttribute('aria-hidden', String(!showPanel));
        panel.querySelectorAll('input').forEach((input) => {
          input.disabled = !showPanel;
        });
      });
    };

    options.forEach((option) => option.addEventListener('change', update));
    update();
  });
}

function initEmailVerificationCodeInput() {
  const forms = document.querySelectorAll('[data-verification-code-form]');
  if (forms.length === 0) return;

  forms.forEach((form) => {
    if (form.dataset.verificationCodeInitialized === 'true') return;
    form.dataset.verificationCodeInitialized = 'true';

    const hidden = form.querySelector('[data-verification-code-hidden]');
    const digits = Array.from(form.querySelectorAll('[data-verification-code-digit]'));
    if (!hidden || digits.length === 0) return;

    const syncHidden = () => {
      hidden.value = digits.map((input) => (input.value || '').replace(/\D/g, '')).join('');
    };

    digits.forEach((input, index) => {
      input.addEventListener('input', () => {
        input.value = (input.value || '').replace(/\D/g, '').slice(0, 1);
        syncHidden();
        if (input.value && index < digits.length - 1) digits[index + 1].focus();
      });

      input.addEventListener('keydown', (event) => {
        if (event.key === 'Backspace' && !input.value && index > 0) {
          digits[index - 1].focus();
        }
        if (event.key === 'ArrowLeft' && index > 0) digits[index - 1].focus();
        if (event.key === 'ArrowRight' && index < digits.length - 1) digits[index + 1].focus();
      });

      input.addEventListener('paste', (event) => {
        const pasted = (event.clipboardData?.getData('text') || '').replace(/\D/g, '').slice(0, digits.length);
        if (!pasted) return;
        event.preventDefault();
        digits.forEach((digitInput, digitIndex) => {
          digitInput.value = pasted[digitIndex] || '';
        });
        syncHidden();
        const nextIndex = Math.min(pasted.length, digits.length - 1);
        digits[nextIndex].focus();
      });
    });

    syncHidden();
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

function initFoundationAlternativePicker() {
  const forms = document.querySelectorAll('[data-foundation-alternative-picker]');
  if (forms.length === 0) return;

  forms.forEach((form) => {
    if (form.dataset.foundationAlternativeInitialized === 'true') return;
    form.dataset.foundationAlternativeInitialized = 'true';

    const recommendedRadio = form.querySelector('input[data-foundation-alternative-recommended]');
    const select = form.querySelector('select[data-foundation-alternative-select]');
    if (!recommendedRadio || !select) return;

    const recommendedCode = (recommendedRadio.value || '').toUpperCase();

    const syncRecommendedRadio = () => {
      const selectedCode = (select.value || '').toUpperCase();
      const shouldCheckRecommended = selectedCode === '' || selectedCode === recommendedCode;
      recommendedRadio.checked = shouldCheckRecommended;
    };

    select.addEventListener('change', syncRecommendedRadio);
    select.addEventListener('input', syncRecommendedRadio);
    recommendedRadio.addEventListener('change', () => {
      if (!recommendedRadio.checked) return;
      select.value = '';
      syncRecommendedRadio();
    });

    syncRecommendedRadio();
  });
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

    const setExpanded = (expanded) => {
      panel.hidden = !expanded;
      trigger.setAttribute('aria-expanded', String(expanded));
    };

    const close = () => setExpanded(false);
    const toggle = () => setExpanded(panel.hidden);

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

    trigger.addEventListener('click', toggle);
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

    setExpanded(false);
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
