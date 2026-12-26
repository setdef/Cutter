# frozen_string_literal: true

require "cutter/file_settings"
require "cutter/tag"
require "support/found_files_test_case"

class SharedEntryTestCase < FoundFilesTestCase
  # Two packages whose last releases are both 0.3.2, and an entry for the file
  # in which each lists those it needs.
  PACKAGES = %w[invoice pdf-invoice].map do |name|
    { "prefix" => "#{name}/", "changelog" => "gems/#{name}/CHANGELOG.md" }
  end.freeze
  NEEDS = { "paths" => "gems/*/needs.yml", "before" => '{package}: "', "after" => '"' }.freeze
  LISTS = %(invoice: "0.3.2"\npdf-invoice: "0.3.2"\ntax: "0.3.2"\n)
  NEXT = Cutter::TargetVersions.new(Cutter::Version.parse("0.4.0"))

  private

  def stated(*entries, packages: PACKAGES, at: 0)
    settings = Cutter::FileSettings.new("packages" => packages, "version-files" => entries)
    settings.packages.to_a.fetch(at).files_at(github, RELEASED, NEXT)
  end

  def behind(...) = stated(...).other_than(NEXT.version).map(&:to_s)
end
