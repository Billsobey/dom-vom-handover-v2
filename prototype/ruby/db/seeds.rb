# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# ========================================
# COURSES
# ========================================
puts "\n📚 Seeding Courses..."

require Rails.root.join("app/services/lowest_tariff_reference")

source_path = LowestTariffReference.source_path
abort("Lowest tariff reference file not found: #{source_path}") unless File.exist?(source_path)

puts "  ↳ Source: #{source_path}"
course_seed_scope = ENV.fetch("COURSE_SEED_SCOPE", "all").to_s.downcase
courses_data =
  case course_seed_scope
  when "sample"
    LowestTariffReference.sample_courses!
  else
    LowestTariffReference.all_courses!
  end
puts "  ↳ Scope: #{course_seed_scope}"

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

legacy_seed_codes = %w[C801 M102 A100 W400 N401 G401 B740]
legacy_seed_codes.each do |legacy_code|
  legacy_course = Course.find_by(code: legacy_code)
  next unless legacy_course

  if legacy_course.clearing_enquiries.exists? || legacy_course.decision_logs.exists?
    legacy_course.update!(
      open: false,
      verbal_offer_allowed: false,
      script_type: "REFER",
      route_type: "REFER",
      cross_sell_options: []
    )
    puts "  ⚠ Archived legacy sample course: #{legacy_code}"
    next
  end

  legacy_course.destroy!
  puts "  ✗ Removed legacy sample course: #{legacy_code}"
end

# NOTE:
# Do not re-run sanitizers against already normalized database copy.
# Sanitizers are designed for raw spreadsheet text and can erase useful
# requirements if applied a second time to normalized values.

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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026003',
    full_name: 'Emily Davis',
    email: 'emily.davis@example.com',
    current_status: 'R_ALERT',
    prior_interest: 'B741',
    alert_reason: 'Failed DBS check',
    ucas_id: '3333333333',
    phone: '07700 900003',
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026014',
    full_name: 'Ava Carter',
    email: 'ava.carter@example.com',
    current_status: '_/F',
    prior_interest: 'V100',
    ucas_id: '1414141414',
    phone: '07700 900014',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026015',
    full_name: 'Mason Green',
    email: 'mason.green@example.com',
    current_status: '_/I',
    prior_interest: 'V100',
    ucas_id: '1515151515',
    phone: '07700 900015',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'UCAS'
  },
  {
    student_id: '2026009',
    full_name: 'Priya Singh',
    email: 'priya.singh@example.com',
    current_status: 'U/F',
    prior_interest: 'G407',
    ucas_id: '9999999999',
    phone: '07700 900009',
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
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
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'UCAS'
  },
  # Clearing registrants from MockSalesforce.js
  {
    ucas_id: '1234567890',
    full_name: 'Emily Thompson',
    email: 'emily.thompson@example.com',
    phone: '07712 345678',
    date_of_birth: Date.parse('2000-01-01'),
    prior_interest: 'V100',
    source: 'advance_registration',
    residency: 'UK'
  },
  {
    ucas_id: '0987654321',
    full_name: 'James Wilson',
    email: 'james.wilson@example.com',
    phone: '07798 654321',
    date_of_birth: Date.parse('2000-01-01'),
    prior_interest: 'G407',
    source: 'previous_enquiry',
    residency: 'UK'
  },
  {
    ucas_id: '5555555555',
    full_name: 'Sophie Roberts',
    email: 'sophie.r@example.com',
    phone: '07700 123456',
    date_of_birth: Date.parse('2000-01-01'),
    prior_interest: 'B741',
    source: 'advance_registration',
    residency: 'UK'
  },
  # Pre-UCAS fixtures for status-check email verification routing into
  # prefilled Clearing (no current-intake confirmation status).
  {
    full_name: 'Pre UCAS Email Only One',
    email: 'preucas.one@example.com',
    phone: '07700 910001',
    date_of_birth: Date.parse('2000-01-01'),
    current_status: nil,
    prior_interest: 'B741',
    intake_year: 2025,
    source: 'pre_ucas_prefill_fixture',
    residency: 'UK',
    clearing_level: 'UG',
    clearing_course_code: 'B741',
    clearing_tariff_points: 124,
    clearing_gcse_requirements_met: true,
    clearing_other_requirements_met: true
  },
  {
    full_name: 'Pre UCAS Email Only Two',
    email: 'preucas.two@example.com',
    phone: '07700 910002',
    date_of_birth: Date.parse('2000-01-01'),
    current_status: nil,
    prior_interest: 'B741',
    intake_year: 2025,
    source: 'pre_ucas_prefill_fixture',
    residency: 'UK',
    clearing_level: 'UG',
    clearing_course_code: 'B741',
    clearing_tariff_points: 112,
    clearing_gcse_requirements_met: true,
    clearing_other_requirements_met: false
  },
  {
    full_name: 'Pre UCAS Email Only Three',
    email: 'preucas.three@example.com',
    phone: '07700 910003',
    date_of_birth: Date.parse('2000-01-01'),
    current_status: nil,
    prior_interest: 'V100',
    intake_year: 2025,
    source: 'pre_ucas_prefill_fixture',
    residency: 'UK',
    clearing_course_code: 'V100',
    clearing_tariff_points: 108,
    clearing_gcse_requirements_met: true
  },
  # Identifier permutations for testing:
  # UCAS, email, SRN combinations across all non-empty possibilities.
  {
    student_id: '2026021',
    ucas_id: '2121212121',
    full_name: 'Permutation All Three',
    email: 'perm.all.three@example.com',
    current_status: '_/_',
    prior_interest: 'V100',
    phone: '07700 900021',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_level: 'UG',
    clearing_course_code: 'B741',
    clearing_tariff_points: 128,
    clearing_gcse_requirements_met: true,
    clearing_other_requirements_met: true,
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    ucas_id: '2222333344',
    full_name: 'Permutation UCAS and Email',
    email: 'perm.ucas.email@example.com',
    current_status: '_/_',
    prior_interest: 'C800',
    phone: '07700 900022',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_level: 'UG',
    clearing_course_code: 'B761',
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    student_id: '2026023',
    ucas_id: '2323232323',
    full_name: 'Permutation UCAS and SRN',
    email: nil,
    current_status: '_/_',
    prior_interest: 'N104',
    phone: '07700 900023',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_level: 'UG',
    clearing_course_code: 'C800',
    clearing_tariff_points: 114,
    clearing_gcse_requirements_met: true,
    clearing_other_requirements_met: false,
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    student_id: '2026024',
    full_name: 'Permutation Email and SRN',
    email: 'perm.email.srn@example.com',
    current_status: '_/_',
    prior_interest: 'B741',
    phone: '07700 900024',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_level: 'UG',
    clearing_course_code: 'B741',
    clearing_tariff_points: 120,
    clearing_gcse_requirements_met: true,
    clearing_other_requirements_met: true,
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    ucas_id: '2525252525',
    full_name: 'Permutation UCAS Only',
    email: nil,
    current_status: '_/_',
    prior_interest: 'G407',
    phone: '07700 900025',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_level: 'UG',
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    full_name: 'Permutation Email Only',
    email: 'perm.email.only@example.com',
    current_status: '_/_',
    prior_interest: 'V100',
    phone: '07700 900026',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_course_code: 'V100',
    clearing_tariff_points: 108,
    clearing_gcse_requirements_met: true,
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    student_id: '2026027',
    full_name: 'Permutation SRN Only',
    email: nil,
    current_status: '_/_',
    prior_interest: 'C800',
    phone: '07700 900027',
    date_of_birth: Date.parse('2000-01-01'),
    clearing_level: 'UG',
    clearing_tariff_points: 96,
    source: 'identifier_permutation_fixture',
    residency: 'UK'
  },
  {
    student_id: '2026031',
    full_name: 'Mia Foster',
    email: 'mia.foster@example.com',
    current_status: 'U/F',
    prior_interest: 'G407',
    ucas_id: '3131313131',
    phone: '07700 900031',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'dom_vom_offered_fixture',
    person_uid: 'person-dom-offered-2026',
    intake_year: 2026,
    dom_offer_made: true
  },
  {
    student_id: '2026032',
    full_name: 'Ravi Menon',
    email: 'ravi.menon@example.com',
    current_status: 'C/F',
    prior_interest: 'N104',
    ucas_id: '3232323232',
    phone: '07700 900032',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'dom_vom_offered_fixture',
    person_uid: 'person-vom-offered-2026',
    intake_year: 2026,
    vom_offer_made: true
  },
  {
    student_id: '2026033',
    full_name: 'Leah Morgan',
    email: 'leah.morgan@example.com',
    current_status: 'C/F',
    prior_interest: 'C800',
    ucas_id: '3333444455',
    phone: '07700 900033',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-intake-2026',
    intake_year: 2026
  },
  {
    student_id: '2026034',
    full_name: 'Harper James',
    email: 'harper.james@example.com',
    current_status: 'C/F',
    prior_interest: 'V100',
    ucas_id: '3434343434',
    phone: '07700 900034',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-cf-ci-2026',
    intake_year: 2026
  },
  {
    student_id: '2026034',
    full_name: 'Harper James',
    email: 'harper.james@example.com',
    current_status: 'C/I',
    prior_interest: 'C800',
    ucas_id: '3434343434',
    phone: '07700 900034',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-cf-ci-2026',
    intake_year: 2026
  },
  {
    student_id: '2026035',
    full_name: 'Isla Turner',
    email: 'isla.turner@example.com',
    current_status: 'U/F',
    prior_interest: 'G407',
    ucas_id: '3535353535',
    phone: '07700 900035',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-uf-ci-2026',
    intake_year: 2026
  },
  {
    student_id: '2026035',
    full_name: 'Isla Turner',
    email: 'isla.turner@example.com',
    current_status: 'C/I',
    prior_interest: 'N104',
    ucas_id: '3535353535',
    phone: '07700 900035',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-uf-ci-2026',
    intake_year: 2026
  },
  {
    student_id: '2026036',
    full_name: 'Mila Cooper',
    email: 'mila.cooper@example.com',
    current_status: 'U/F',
    prior_interest: 'V100',
    ucas_id: '3636363636',
    phone: '07700 900036',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-uf-ui-2026',
    intake_year: 2026
  },
  {
    student_id: '2026036',
    full_name: 'Mila Cooper',
    email: 'mila.cooper@example.com',
    current_status: 'U/I',
    prior_interest: 'C800',
    ucas_id: '3636363636',
    phone: '07700 900036',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-uf-ui-2026',
    intake_year: 2026
  },
  {
    student_id: '2026033',
    full_name: 'Leah Morgan',
    email: 'leah.morgan@example.com',
    current_status: 'U/I',
    prior_interest: 'V100',
    ucas_id: '3333444455',
    phone: '07700 900033',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-intake-2026',
    intake_year: 2026
  },
  {
    student_id: '2026033',
    full_name: 'Leah Morgan',
    email: 'leah.morgan@example.com',
    current_status: 'R',
    prior_interest: 'C800',
    ucas_id: '3333444455',
    phone: '07700 900033',
    date_of_birth: Date.parse('2000-01-01'),
    residency: 'UK',
    source: 'multi_application_fixture',
    person_uid: 'person-multi-intake-2026',
    intake_year: 2025
  }
]

fixture_sources = applicants_data.map { |row| row[:source] }.compact.uniq
Applicant.where(source: fixture_sources).delete_all if fixture_sources.any?

applicants_data.each do |applicant_attrs|
  applicant_attrs = applicant_attrs.dup
  applicant_attrs[:intake_year] ||= 2026
  applicant_attrs[:person_uid] ||= applicant_attrs[:student_id].presence ||
                                   applicant_attrs[:ucas_id].presence ||
                                   applicant_attrs[:email].to_s.downcase.presence

  lookup_key =
    if applicant_attrs[:person_uid].present? && applicant_attrs[:intake_year].present? && applicant_attrs[:prior_interest].present?
      {
        person_uid: applicant_attrs[:person_uid],
        intake_year: applicant_attrs[:intake_year],
        prior_interest: applicant_attrs[:prior_interest]
      }
    elsif applicant_attrs[:student_id].present?
      { student_id: applicant_attrs[:student_id] }
    elsif applicant_attrs[:ucas_id].present?
      { ucas_id: applicant_attrs[:ucas_id] }
    elsif applicant_attrs[:email].present?
      { email: applicant_attrs[:email] }
    else
      { full_name: applicant_attrs[:full_name], date_of_birth: applicant_attrs[:date_of_birth] }
    end

  scoped_lookup_key = applicant_attrs[:source].present? ? lookup_key.merge(source: applicant_attrs[:source]) : lookup_key
  applicant = Applicant.find_or_initialize_by(scoped_lookup_key)
  applicant.assign_attributes(applicant_attrs)
  if applicant.new_record?
    applicant.save!
    puts "  ✓ Created: #{applicant.full_name} (#{applicant.student_id || applicant.ucas_id || applicant.email || 'no-identifier'})"
  else
    applicant.save! if applicant.changed?
    puts "  → Updated: #{applicant.full_name}"
  end
end

puts "✅ Seeded #{Applicant.count} applicants"

ucas_course_integrity_issues = Applicant.where.not(ucas_id: [nil, ""]).filter_map do |applicant|
  code = applicant.prior_interest.to_s.strip
  next if code.blank?
  next if Course.exists?(code: code)

  {
    applicant_id: applicant.id,
    full_name: applicant.full_name,
    ucas_id: applicant.ucas_id,
    prior_interest: code
  }
end

if ucas_course_integrity_issues.any?
  puts "❌ Invalid UCAS-linked course mappings detected:"
  ucas_course_integrity_issues.each do |issue|
    puts "  - applicant_id=#{issue[:applicant_id]}, name=#{issue[:full_name]}, ucas_id=#{issue[:ucas_id]}, prior_interest=#{issue[:prior_interest]}"
  end
  raise "Seed data contains applicants with UCAS IDs mapped to non-existent course codes."
end

prefill_fixture_integrity_issues = Applicant.where(source: "pre_ucas_prefill_fixture").filter_map do |applicant|
  next if applicant.email.to_s.downcase.blank?
  next unless ["preucas.one@example.com", "preucas.two@example.com"].include?(applicant.email.to_s.downcase)

  course_code = applicant.clearing_course_code.to_s.strip
  course = Course.find_by(code: course_code)

  if course.blank?
    {
      email: applicant.email,
      clearing_course_code: course_code,
      issue: "clearing_course_code does not map to an existing course"
    }
  elsif !course.gcse_requirements.present? || !course.parsed_other_entry_requirements[:items].present?
    {
      email: applicant.email,
      clearing_course_code: course_code,
      issue: "course must have both GCSE and additional requirements for prefill test pattern"
    }
  end
end

if prefill_fixture_integrity_issues.any?
  puts "❌ Invalid pre-UCAS prefill fixtures detected:"
  prefill_fixture_integrity_issues.each do |issue|
    puts "  - email=#{issue[:email]}, course=#{issue[:clearing_course_code]}, issue=#{issue[:issue]}"
  end
  raise "Seed data contains invalid pre-UCAS prefill fixtures."
end

invalid_offer_permutations = Applicant.all.group_by { |applicant| [applicant.person_uid, applicant.intake_year] }
                                      .each_with_object([]) do |((person_uid, intake_year), rows), invalid|
  next if rows.empty?

  firm_count = rows.count { |row| Applicant::FIRM_STATUSES.include?(row.current_status) }
  insurance_count = rows.count { |row| Applicant::INSURANCE_STATUSES.include?(row.current_status) }
  dom_vom_count = rows.count(&:dom_vom_offered?)
  statuses = rows.map(&:current_status).sort
  blank_student_id_present = rows.any? { |row| row.student_id.to_s.strip.blank? }
  blank_ucas_id_present = rows.any? { |row| row.ucas_id.to_s.strip.blank? }
  multiple_student_ids = rows.map { |row| row.student_id.to_s.strip.presence }.compact.uniq.size > 1
  multiple_ucas_ids = rows.map { |row| row.ucas_id.to_s.strip.presence }.compact.uniq.size > 1
  allowed_dual_status = Applicant::ALLOWED_DUAL_STATUS_COMBINATIONS.include?(statuses)
  has_status_permutation_issue =
    if rows.size == 2
      !allowed_dual_status
    elsif rows.size > 2
      true
    else
      false
    end
  has_identifier_issue = rows.size > 1 && (blank_student_id_present || blank_ucas_id_present || multiple_student_ids || multiple_ucas_ids)
  has_offer_count_issue = firm_count > 1 || insurance_count > 1 || dom_vom_count > 1

  next unless has_status_permutation_issue || has_identifier_issue || has_offer_count_issue

  invalid << {
    person_uid: person_uid,
    intake_year: intake_year,
    applications_count: rows.size,
    statuses: statuses.join(", "),
    firm_count: firm_count,
    insurance_count: insurance_count,
    dom_vom_count: dom_vom_count,
    student_ids: rows.map(&:student_id).uniq.join(", "),
    ucas_ids: rows.map(&:ucas_id).uniq.join(", ")
  }
end

if invalid_offer_permutations.any?
  puts "❌ Invalid offer permutations detected:"
  invalid_offer_permutations.each { |row| puts "  - #{row}" }
  raise "Seed data contains impossible firm/insurance/DOM-VOM permutations."
end

puts "\n🎉 Seeding completed successfully!"
puts "📊 Summary:"
puts "  - #{Course.count} courses"
puts "  - #{Applicant.count} applicants"
