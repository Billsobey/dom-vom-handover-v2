# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# ========================================
# COURSES
# ========================================
puts "\n📚 Seeding Courses..."

courses_data = [
  {
    code: 'V100',
    name: 'BA (Hons) History',
    tariff_points: 104,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English and Maths',
    entry_requirements: 'Typical offer: 104 UCAS tariff points from A-levels or equivalent',
    cross_sell_options: []
  },
  {
    code: 'C800',
    name: 'BSc (Hons) Psychology',
    tariff_points: 112,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English, Maths and Science',
    entry_requirements: 'Typical offer: 112 UCAS tariff points from A-levels or equivalent. Must include a science subject.',
    cross_sell_options: ['BSc (Hons) Psychology with Integrated Foundation']
  },
  {
    code: 'C801',
    name: 'BSc (Hons) Psychology with Integrated Foundation',
    tariff_points: 64,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: true,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English and Maths',
    entry_requirements: 'Typical offer: 64 UCAS tariff points from A-levels or equivalent. 4-year degree including foundation year.',
    cross_sell_options: []
  },
  {
    code: 'B741',
    name: 'BSc (Hons) Adult Nursing',
    tariff_points: 120,
    script_type: 'RED',
    route_type: 'INTERVIEW',
    open: true,
    verbal_offer_allowed: false,
    is_foundation: false,
    deferrals_accepted: false,
    academic_call_required: true,
    gcse_requirements: 'GCSE Grade 4/C in English, Maths and Science',
    entry_requirements: 'Typical offer: 120 UCAS tariff points. Interview and DBS check required. Must demonstrate values-based practice.',
    cross_sell_options: ['BSc (Hons) Mental Health Nursing', 'BSc (Hons) Learning Disability Nursing']
  },
  {
    code: 'N104',
    name: 'BA (Hons) Business Management',
    tariff_points: 96,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English and Maths',
    entry_requirements: 'Typical offer: 96 UCAS tariff points from A-levels or equivalent',
    cross_sell_options: ['BA (Hons) International Business', 'BA (Hons) Business and Marketing']
  },
  {
    code: 'G407',
    name: 'BSc (Hons) Computer Science',
    tariff_points: 120,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English and Maths',
    entry_requirements: 'Typical offer: 120 UCAS tariff points from A-levels or equivalent. Maths A-level preferred.',
    cross_sell_options: ['BSc (Hons) Software Engineering', 'BSc (Hons) Cyber Security']
  },
  {
    code: 'M102',
    name: 'MPharm (Hons) Pharmacy',
    tariff_points: 136,
    script_type: 'REFER',
    route_type: 'REFER',
    open: false,
    verbal_offer_allowed: false,
    is_foundation: false,
    deferrals_accepted: false,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 6/B in English, Maths and Science',
    entry_requirements: 'This course is delivered at University of Bath. Please refer to their admissions team.',
    cross_sell_options: []
  },
  {
    code: 'A100',
    name: 'MBBS Medicine',
    tariff_points: 144,
    script_type: 'REFER',
    route_type: 'REFER',
    open: false,
    verbal_offer_allowed: false,
    is_foundation: false,
    deferrals_accepted: false,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 7/A in English, Maths and Sciences',
    entry_requirements: 'Medicine is excluded from online clearing offers. All applications must go through UCAS and formal interview process.',
    cross_sell_options: []
  },
  {
    code: 'W400',
    name: 'BA (Hons) Fine Art',
    tariff_points: 104,
    script_type: 'BLUE',
    route_type: 'PORTFOLIO',
    open: true,
    verbal_offer_allowed: false,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: true,
    gcse_requirements: 'GCSE Grade 4/C in English',
    entry_requirements: 'Typical offer: 104 UCAS tariff points. Portfolio review required. Strong creative practice essential.',
    cross_sell_options: ['BA (Hons) Illustration', 'BA (Hons) Photography']
  },
  {
    code: 'N401',
    name: 'BA (Hons) Accounting and Finance',
    tariff_points: 112,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English and Maths (Grade 5/B preferred)',
    entry_requirements: 'Typical offer: 112 UCAS tariff points. Maths A-level or equivalent preferred.',
    cross_sell_options: ['BA (Hons) Business Management']
  },
  {
    code: 'L301',
    name: 'BA (Hons) Sociology',
    tariff_points: 96,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: false,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English',
    entry_requirements: 'Typical offer: 96 UCAS tariff points from A-levels or equivalent',
    cross_sell_options: ['BA (Hons) Criminology', 'BA (Hons) Politics']
  },
  {
    code: 'G401',
    name: 'BSc (Hons) Computer Science with Foundation Year',
    tariff_points: 72,
    script_type: 'GREEN',
    route_type: 'VERBAL_OFFER',
    open: true,
    verbal_offer_allowed: true,
    is_foundation: true,
    deferrals_accepted: true,
    academic_call_required: false,
    gcse_requirements: 'GCSE Grade 4/C in English and Maths',
    entry_requirements: 'Typical offer: 72 UCAS tariff points. 4-year degree including foundation year.',
    cross_sell_options: []
  },
  {
    code: 'B740',
    name: 'BSc (Hons) Mental Health Nursing',
    tariff_points: 120,
    script_type: 'RED',
    route_type: 'INTERVIEW',
    open: true,
    verbal_offer_allowed: false,
    is_foundation: false,
    deferrals_accepted: false,
    academic_call_required: true,
    gcse_requirements: 'GCSE Grade 4/C in English, Maths and Science',
    entry_requirements: 'Typical offer: 120 UCAS tariff points. Interview, DBS check and occupational health clearance required.',
    cross_sell_options: ['BSc (Hons) Adult Nursing']
  }
]

courses_data.each do |course_attrs|
  course = Course.find_or_initialize_by(code: course_attrs[:code])
  course.assign_attributes(course_attrs)
  if course.new_record?
    course.save!
    puts "  ✓ Created: #{course.code} - #{course.name}"
  else
    course.save! if course.changed?
    puts "  → Updated: #{course.code} - #{course.name}"
  end
end

puts "✅ Seeded #{Course.count} courses"

# ========================================
# APPLICANTS (Test Data)
# ========================================
puts "\n👥 Seeding Test Applicants..."

applicants_data = [
  {
    student_id: '2026001',
    full_name: 'Sarah Smith',
    email: 'sarah.smith@example.com',
    current_status: 'U/F',
    prior_interest: 'V100',
    ucas_id: '1111111111',
    phone: '07700 900001',
    date_of_birth: Date.parse('2006-05-12'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026002',
    full_name: 'John Doe',
    email: 'john.doe@example.com',
    current_status: 'C/F',
    prior_interest: 'C800',
    ucas_id: '2222222222',
    phone: '07700 900002',
    date_of_birth: Date.parse('2006-03-22'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026003',
    full_name: 'Emily Davis',
    email: 'emily.davis@example.com',
    current_status: 'R_ALERT',
    prior_interest: 'B741',
    alert_reason: 'Safeguarding check required',
    ucas_id: '3333333333',
    phone: '07700 900003',
    date_of_birth: Date.parse('2006-07-08'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026004',
    full_name: 'Michael Brown',
    email: 'michael.brown@example.com',
    current_status: 'C/I',
    prior_interest: 'N104',
    ucas_id: '4444444444',
    phone: '07700 900004',
    date_of_birth: Date.parse('2006-01-15'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026005',
    full_name: 'Amira Patel',
    email: 'amira.patel@example.com',
    current_status: 'U/I',
    prior_interest: 'C800',
    ucas_id: '5555555555',
    phone: '07700 900005',
    date_of_birth: Date.parse('2006-11-30'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026006',
    full_name: 'Tom Riley',
    email: 'tom.riley@example.com',
    current_status: '_/_',
    prior_interest: 'V100',
    ucas_id: '6666666666',
    phone: '07700 900006',
    date_of_birth: Date.parse('2006-09-18'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026007',
    full_name: 'Lucy Chen',
    email: 'lucy.chen@example.com',
    current_status: 'U/_',
    prior_interest: 'N104',
    ucas_id: '7777777777',
    phone: '07700 900007',
    date_of_birth: Date.parse('2006-02-25'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026008',
    full_name: 'Noah Wright',
    email: 'noah.wright@example.com',
    current_status: 'C/_',
    prior_interest: 'C800',
    ucas_id: '8888888888',
    phone: '07700 900008',
    date_of_birth: Date.parse('2006-06-05'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026009',
    full_name: 'Priya Singh',
    email: 'priya.singh@example.com',
    current_status: 'R',
    prior_interest: 'G407',
    ucas_id: '9999999999',
    phone: '07700 900009',
    date_of_birth: Date.parse('2006-04-14'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026010',
    full_name: 'Leo Martin',
    email: 'leo.martin@example.com',
    current_status: 'W',
    prior_interest: 'V100',
    ucas_id: '1010101010',
    phone: '07700 900010',
    date_of_birth: Date.parse('2006-12-01'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026011',
    full_name: 'Grace Evans',
    email: 'grace.evans@example.com',
    current_status: 'D',
    prior_interest: 'N104',
    ucas_id: '0101010101',
    phone: '07700 900011',
    date_of_birth: Date.parse('2006-08-20'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026012',
    full_name: 'Hannah Moore',
    email: 'hannah.moore@example.com',
    current_status: 'C/D',
    prior_interest: 'C800',
    ucas_id: '1212121212',
    phone: '07700 900012',
    date_of_birth: Date.parse('2006-10-11'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026013',
    full_name: 'Owen Price',
    email: 'owen.price@example.com',
    current_status: 'U/D',
    prior_interest: 'V100',
    ucas_id: '1313131313',
    phone: '07700 900013',
    date_of_birth: Date.parse('2006-03-07'),
    residency: 'UK',
    source: 'UCAS'
  },
  # Clearing registrants from MockSalesforce.js
  {
    ucas_id: '1234567890',
    full_name: 'Emily Thompson',
    email: 'emily.thompson@example.com',
    phone: '07712 345678',
    date_of_birth: Date.parse('2006-03-15'),
    prior_interest: 'V100',
    source: 'advance_registration',
    residency: 'UK'
  },
  {
    ucas_id: '0987654321',
    full_name: 'James Wilson',
    email: 'james.wilson@example.com',
    phone: '07798 654321',
    date_of_birth: Date.parse('2006-08-22'),
    prior_interest: 'G407',
    source: 'previous_enquiry',
    residency: 'UK'
  },
  {
    ucas_id: '5555555555',
    full_name: 'Sophie Roberts',
    email: 'sophie.r@example.com',
    phone: '07700 123456',
    date_of_birth: Date.parse('2006-01-10'),
    prior_interest: 'B741',
    source: 'advance_registration',
    residency: 'UK'
  }
]

applicants_data.each do |applicant_attrs|
  # Find by student_id or ucas_id
  applicant = Applicant.find_or_initialize_by(
    applicant_attrs[:student_id] ? { student_id: applicant_attrs[:student_id] } : { ucas_id: applicant_attrs[:ucas_id] }
  )
  applicant.assign_attributes(applicant_attrs)
  if applicant.new_record?
    applicant.save!
    puts "  ✓ Created: #{applicant.full_name} (#{applicant.student_id || applicant.ucas_id})"
  else
    applicant.save! if applicant.changed?
    puts "  → Updated: #{applicant.full_name}"
  end
end

puts "✅ Seeded #{Applicant.count} applicants"

puts "\n🎉 Seeding completed successfully!"
puts "📊 Summary:"
puts "  - #{Course.count} courses"
puts "  - #{Applicant.count} applicants"
