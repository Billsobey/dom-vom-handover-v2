# frozen_string_literal: true

require "json"

namespace :lowest_tariff do
  def source_path
    Rails.root.join("..", "Projects", "Digital Offer Making", "prototypes", "app", "src", "data", "Lowest_Tariff_Link.json").expand_path
  end

  def parse_tariff(entry_reqs)
    return nil if entry_reqs.blank?

    # Mirrors the prototype logic: look for "A Levels: XX points" (also A-Level/A Level variants)
    m = entry_reqs.match(/A[\s-]?Levels?:\s*(\d+)\s*points/i)
    return m[1].to_i if m

    nil
  end

  def is_foundation?(course_name)
    return false if course_name.blank?

    course_name.match?(/foundation\s*year/i) || course_name.match?(/with\s*(integrated\s+)?foundation/i)
  end

  def normalise_script_type(raw_script)
    value = raw_script.to_s.strip.upcase
    return "REFER" if value.blank?
    return "GREEN" if value.start_with?("GREEN")
    return "BLUE" if value.start_with?("BLUE")
    return "RED" if value.start_with?("RED")
    return "REFER" if value.include?("REFER") || value.include?("ADMISSIONS")

    # Default-safe fallback to enum-supported value.
    "REFER"
  end

  def normalise(raw)
    info = raw.fetch("courseInfo")
    name = info["COURSE NAME"].to_s
    code = info["Course Code"].to_s.upcase

    cross = [
      info["Cross sell option 1"],
      info["Cross sell option 2"],
      info["Cross sell option 3"]
    ].map { |v| v.to_s.strip }
     .reject { |v| v.blank? || v.upcase == "NA" }

    script_type = normalise_script_type(info["Which script?"])
    route_type =
      case script_type
      when "GREEN" then "VERBAL_OFFER"
      when "BLUE" then "PORTFOLIO"
      when "RED" then "INTERVIEW"
      else "REFER"
      end

    {
      code: code,
      name: name,
      open: info["Course open?"].to_s.strip.upcase == "YES",
      verbal_offer_allowed: info["Verbal offer?"].to_s.strip.upcase == "YES",
      script_type: script_type.presence || "REFER",
      route_type: route_type,
      gcse_requirements: info["GCSE requirements"].presence,
      tariff_points: parse_tariff(info["Entry requirements 2025"]),
      entry_requirements: info["Entry requirements 2025"].to_s,
      is_foundation: is_foundation?(name),
      cross_sell_options: cross,
      deferrals_accepted: info["Deferrals for 2026 accepted?"].to_s.strip.upcase == "YES",
      academic_call_required: info["Academic to speak to all students that meet"].to_s.include?("YES")
    }
  rescue KeyError
    nil
  end

  desc "Import/refresh Course rows from the prototype's Lowest_Tariff_Link.json (does not copy the file)."
  task import: :environment do
    path = source_path
    abort("Source JSON not found: #{path}") unless File.exist?(path)

    raw = JSON.parse(File.read(path))
    puts "Loaded #{raw.length} raw rows from #{path}"

    imported = 0
    skipped = 0
    updated = 0

    raw.each do |row|
      attrs = normalise(row)
      unless attrs && attrs[:code].present?
        skipped += 1
        next
      end

      course = Course.find_or_initialize_by(code: attrs[:code])
      course.assign_attributes(attrs)

      if course.new_record?
        course.save!
        imported += 1
      elsif course.changed?
        course.save!
        updated += 1
      else
        skipped += 1
      end
    end

    puts "Created: #{imported} | Updated: #{updated} | Skipped/Unchanged/Invalid: #{skipped}"
  end
end
