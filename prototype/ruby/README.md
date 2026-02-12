# UoP DOM 2026 - Digital Offer Making (Clearing System)

A modern clearing and offer-making application built for the University of Plymouth, designed to streamline the undergraduate clearing process with dual view modes for students (DOM - Digital Offer Making) and agents (VOM - Verbal Offer Making).

## 📋 Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Running the Application](#running-the-application)
- [Architecture](#architecture)
- [Development](#development)
- [Testing](#testing)
- [Deployment](#deployment)
- [License and Credits](#license-and-credits)

---

## ✨ Features

### Clearing Wizard Flow
- **Multi-step triage process** - Guides applicants through eligibility screening
- **Residency classification** - UK vs International student routing
- **Study level selection** - Undergraduate vs Postgraduate options
- **Course selection** - Interactive course picker with 13+ courses
- **Tariff calculator integration** - UCAS points-based eligibility checking
- **UCAS ID lookup** - Pre-fills applicant data when available

### Dual View Modes
- **DOM (Digital Offer Making)** - Student-facing view with simplified UI
- **VOM (Verbal Offer Making)** - Agent view with full controls (orange theme)
- **Session persistence** - View mode saved across page navigation

### Intelligent Decision Engine
- **Automated offer calculations** - Based on tariff points and course requirements
- **Script routing** - GREEN (verbal offer), RED (interview), BLUE (portfolio), REFER (escalation)
- **Cross-sell recommendations** - Suggests alternative courses based on eligibility
- **Foundation year routing** - Automatic downgrade suggestions for borderline applicants

### Post-Offer Management
- **Email confirmations** - Automated offer letters sent to applicants
- **UCAS integration ready** - Prepared for Salesforce/UCAS data sync
- **Decision logging** - Complete audit trail of all offer decisions
- **Status tracking** - Real-time enquiry status monitoring

### Interactive UI
- **Tile-based selectors** - Touch-friendly, accessible navigation
- **Real-time form validation** - Client-side validation for faster UX
- **UCAS ID formatting** - Automatic 10-digit validation
- **Tariff point helpers** - Contextual guidance for entry requirements

---

## 🔧 Prerequisites

Before you begin, ensure you have the following installed:

- **Ruby** 3.2.3 (exact version - see `.ruby-version`)
- **Rails** 8.1.2
- **Node.js** 18+ (for asset compilation and importmap)
- **SQLite3** (default database)
- **Git** (for version control)

### Verify Prerequisites

```bash
ruby -v        # Should show ruby 3.2.3
rails -v       # Should show Rails 8.1.2
node -v        # Should show v18.x or higher
sqlite3 --version
```

---

## 📦 Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd uop-dom-2026
```

### 2. Install Ruby Dependencies

```bash
bundle install
```

If you encounter issues with the `sqlite3` gem, you may need to install SQLite development libraries:

```bash
# Ubuntu/Debian
sudo apt-get install libsqlite3-dev

# macOS
brew install sqlite3
```

### 3. Set Up the Database

```bash
# Create the database
bin/rails db:create

# Run migrations
bin/rails db:migrate

# Seed sample data (courses + test applicants)
bin/rails db:seed
```

The seed file includes:
- **13 courses** spanning various disciplines (History, Psychology, Nursing, Business, Computer Science, etc.)
- **16 test applicants** with different UCAS statuses for testing
- Pre-configured tariff requirements and script types

---

## 🚀 Running the Application

### Development Server

Start the Rails development server:

```bash
bin/dev
```

Or use the standard Rails server command:

```bash
bin/rails server
# or
rails s
```

The application will be available at:
- **URL:** [http://localhost:3000](http://localhost:3000)
- **Default view:** DOM (Student View)
- **Switch to VOM:** Click "Agent View (VOM)" in the top-right header

### Available Routes

| Path | Description |
|------|-------------|
| `/` | Homepage - Clearing wizard start |
| `/clearing/start` | Begin clearing flow |
| `/clearing/triage_residency` | Residency selection (UK/International) |
| `/clearing/triage_main` | Main triage questions |
| `/clearing/level_select` | Study level (UG/PG) |
| `/clearing/course_select` | Course selection |
| `/clearing/grade_input` | UCAS tariff input |
| `/clearing/result` | Eligibility result + offer |
| `/clearing/ucas_lookup` | UCAS ID lookup |
| `/clearing/offer_complete` | Confirmation page |
| `/status_check` | Check application status |
| `/courses` | Browse all courses |
| `/api/decisions` | Decision API endpoint |
| `/api/enquiries` | Enquiry submission endpoint |

---

## 🏗️ Architecture

### MVC Structure

```
app/
├── controllers/
│   ├── clearing_controller.rb       # Main clearing wizard flow
│   ├── status_check_controller.rb   # Application status lookup
│   ├── courses_controller.rb        # Course browsing
│   └── api/
│       ├── decisions_controller.rb  # API for decision recording
│       └── enquiries_controller.rb  # API for enquiry submission
├── models/
│   ├── applicant.rb                 # Student/applicant data
│   ├── course.rb                    # Course catalog
│   ├── clearing_enquiry.rb          # Enquiry records
│   └── decision_log.rb              # Decision audit trail
├── services/
│   ├── offer_calculator_service.rb  # Business logic for offers
│   └── salesforce_service.rb        # External CRM integration stub
├── views/
│   ├── clearing/                    # Wizard step views
│   ├── status_check/                # Status lookup views
│   └── layouts/
│       └── application.html.erb     # Main layout with DOM/VOM toggle
└── javascript/
    ├── application.js               # Vanilla JS enhancements
    └── controllers/                 # Stimulus controllers
        ├── view_toggle_controller.js      # DOM/VOM switcher
        ├── tile_selector_controller.js    # Tile selection UI
        ├── form_validation_controller.js  # Form helpers
        ├── ucas_formatter_controller.js   # UCAS ID formatting
        └── tariff_calculator_controller.js # Tariff hints
```

### Services Layer

**`OfferCalculatorService`**
- Evaluates eligibility based on tariff points
- Determines script type (GREEN/RED/BLUE/REFER)
- Suggests alternative courses
- Handles foundation year recommendations

**`SalesforceService`** (stub)
- Prepared for Salesforce API integration
- Enquiry submission
- Applicant data retrieval
- Decision logging

### Database Models

**Applicant**
- Stores student information (name, email, UCAS ID, phone, DOB)
- Tracks current status (U/F, C/F, R_ALERT, etc.)
- Links to prior interest courses

**Course**
- Course catalog (code, name, tariff points)
- Script type and route type configuration
- Cross-sell options for alternative suggestions
- Foundation year flag
- Open/closed status

**ClearingEnquiry**
- Records each clearing interaction
- Tracks source (web, phone, email)
- Links to applicant and selected course
- Status workflow (pending → offer_made → accepted)

**DecisionLog**
- Complete audit trail of all decisions
- Stores decision type, outcome, and reasoning
- Links to course and applicant
- Timestamp and decision maker tracking

---

## 🛠️ Development

### Adding New Courses

1. **Edit the seed file** (`db/seeds.rb`) or add directly via Rails console:

```ruby
Course.create!(
  code: 'L100',
  name: 'BA (Hons) Economics',
  tariff_points: 112,
  script_type: 'GREEN',
  route_type: 'VERBAL_OFFER',
  open: true,
  verbal_offer_allowed: true,
  is_foundation: false,
  deferrals_accepted: true,
  academic_call_required: false,
  gcse_requirements: 'GCSE Grade 4/C in English and Maths',
  entry_requirements: 'Typical offer: 112 UCAS tariff points',
  cross_sell_options: ['N104']
)
```

2. **Update the course selector view** (`app/views/clearing/course_select.html.erb`):

```erb
<%= f.select :course_code, 
    options_for_select([
      # ... existing courses ...
      ['BA (Hons) Economics', 'L100']
    ]) %>
```

### Customizing the UI

**Changing Colors:**
Edit `app/assets/stylesheets/application.css`:

```css
:root {
  --uop-blue: #0066cc;      /* Primary brand color */
  --uop-white: #ffffff;
  --uop-dark-grey: #333333;
  /* Add your custom colors here */
}
```

**Modifying the Header:**
Edit `app/views/shared/_header.html.erb` to change branding or toggle behavior.

**Styling Forms:**
All form styles are in `application.css` under `.card`, `.input-big`, `.primary-btn`, etc.

### Extending the Decision Engine

The `OfferCalculatorService` contains the core business logic. To modify offer rules:

1. Open `app/services/offer_calculator_service.rb`
2. Adjust the `calculate_eligibility` method
3. Update `determine_script_type` for routing logic
4. Modify `suggest_alternatives` for cross-selling behavior

Example customization:

```ruby
def calculate_eligibility(applicant_tariff, course)
  required_tariff = course.tariff_points
  
  # Custom logic: Give 10-point flexibility for mature students
  if applicant_age > 21
    required_tariff -= 10
  end
  
  if applicant_tariff >= required_tariff
    { eligible: true, outcome: 'VERBAL_OFFER' }
  else
    # ... alternative logic ...
  end
end
```

### JavaScript Enhancements

The application uses **Rails 8 Importmap** with Stimulus controllers.

**Adding a new Stimulus controller:**

1. Create a new file in `app/javascript/controllers/`:

```javascript
// app/javascript/controllers/my_feature_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["output"]
  
  connect() {
    console.log("My feature controller connected!")
  }
  
  doSomething(event) {
    this.outputTarget.textContent = "It works!"
  }
}
```

2. Use it in your view:

```erb
<div data-controller="my-feature">
  <button data-action="click->my-feature#doSomething">Click Me</button>
  <span data-my-feature-target="output"></span>
</div>
```

---

## 🧪 Testing

### Running Tests

Currently, the application is set up for testing but tests need to be added.

To run tests when available:

```bash
# Run all tests
bin/rails test

# Run specific test file
bin/rails test test/models/course_test.rb

# Run with coverage
COVERAGE=true bin/rails test
```

### Test Data

The seed file includes test applicants with various statuses:

- **Sarah Smith** (UCAS ID: `1111111111`) - U/F status
- **John Doe** (UCAS ID: `2222222222`) - C/F status
- **Emily Davis** (UCAS ID: `3333333333`) - R_ALERT status
- **Emily Thompson** (UCAS ID: `1234567890`) - Advance registration
- **James Wilson** (UCAS ID: `0987654321`) - Previous enquiry

Use these UCAS IDs in the `/clearing/ucas_lookup` step to test lookup functionality.

### Manual Testing Checklist

- [ ] Complete clearing flow from start to offer
- [ ] Test DOM/VOM toggle and session persistence
- [ ] Verify UCAS ID validation (must be 10 digits)
- [ ] Test course selection and form submission
- [ ] Verify tariff calculator ranges (0-200 typical)
- [ ] Test status check with known UCAS IDs
- [ ] Verify email confirmation display
- [ ] Test cross-sell alternatives for ineligible applicants
- [ ] Verify RED script routing (nursing, etc.)
- [ ] Test REFER script routing (medicine, pharmacy)

---

## 🚢 Deployment

### Production Considerations

**Environment Variables:**
Create a `.env` file (not committed to Git) with:

```bash
# Rails
RAILS_ENV=production
SECRET_KEY_BASE=<generate with `bin/rails secret`>

# Database (if using PostgreSQL in production)
DATABASE_URL=postgres://user:pass@host:5432/dbname

# External Services
SALESFORCE_API_URL=https://api.salesforce.com
SALESFORCE_API_KEY=your_api_key_here

# Email (ActionMailer)
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your_email@gmail.com
SMTP_PASSWORD=your_app_password

# Application
CLEARING_ADMIN_EMAIL=clearing@plymouth.ac.uk
```

**Database Setup:**

For production, migrate from SQLite to PostgreSQL:

1. Update `Gemfile`:

```ruby
gem 'pg', '~> 1.1'
```

2. Update `config/database.yml`:

```yaml
production:
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
  url: <%= ENV['DATABASE_URL'] %>
```

3. Run migrations:

```bash
RAILS_ENV=production bin/rails db:create db:migrate db:seed
```

**Asset Compilation:**

```bash
RAILS_ENV=production bin/rails assets:precompile
```

**Starting Production Server:**

```bash
RAILS_ENV=production bin/rails server -p 3000
```

Or use a production-grade server like Puma with a configuration file.

### Docker Deployment

A `Dockerfile` is included in the repository. Build and run:

```bash
docker build -t uop-dom-2026 .
docker run -p 3000:3000 -e RAILS_ENV=production uop-dom-2026
```

### Kamal Deployment

The application includes Kamal for zero-downtime deployments:

```bash
# Install Kamal
gem install kamal

# Initialize deployment
kamal init

# Configure `.kamal/deploy.yml` with your server details

# Deploy
kamal deploy
```

---

## 📄 License and Credits

### Credits

This application is based on the **Digital Offer Making (DOM)** prototype developed for the University of Plymouth clearing process. It demonstrates a modern approach to clearing workflows with dual student/agent view modes.

**Built with:**
- Ruby on Rails 8.1.2
- Hotwire (Turbo + Stimulus)
- Custom CSS with CSS Variables (University of Plymouth brand colors)
- SQLite3 (development)
- Rails Importmap

### License

This project is proprietary to the University of Plymouth. All rights reserved.

For questions or support, contact the Digital Admissions team.

---

## 🤝 Contributing

To contribute to this project:

1. Create a feature branch (`git checkout -b feature/my-feature`)
2. Make your changes and commit (`git commit -am 'Add new feature'`)
3. Push to the branch (`git push origin feature/my-feature`)
4. Create a Pull Request

### Code Style

The project follows Ruby and Rails best practices:
- Use Rubocop for linting (`bundle exec rubocop`)
- Follow Rails conventions (RESTful routes, service objects for business logic)
- Keep controllers thin, models focused
- Write descriptive commit messages

---

**🎓 University of Plymouth - Clearing 2026**
