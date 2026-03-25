# frozen_string_literal: true

require Rails.root.join("app/services/lowest_tariff_reference")

namespace :lowest_tariff do
  desc "Import/refresh Course rows from the prototype's Lowest_Tariff_Link.json (does not copy the file)."
  task import: :environment do
    path = LowestTariffReference.source_path
    abort("Source JSON not found: #{path}") unless File.exist?(path)

    raw = LowestTariffReference.load_raw_rows(path: path)
    puts "Loaded #{raw.length} raw rows from #{path}"

    imported = 0
    skipped = 0
    updated = 0

    raw.each do |row|
      attrs = LowestTariffReference.normalise(row)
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
