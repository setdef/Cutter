# frozen_string_literal: true

require "cutter/file_settings"
require "cutter/tag"
require "support/found_files_test_case"

class LockfilePinsTestCase < FoundFilesTestCase
  # Two gems of one repository, of which receipt requires invoice at exactly
  # its version.
  LOCK = <<~LOCK
    PATH
      remote: gems/invoice
      specs:
        invoice (0.3.2)

    PATH
      remote: gems/receipt
      specs:
        receipt (1.2.0)
          invoice (= 0.3.2)
          pdf-invoice (= 0.3.2)

    CHECKSUMS
      invoice (0.3.2)
      receipt (1.2.0)
  LOCK
  BETA = Data.define(:version).new(Cutter::Version.parse("2.0.0-beta.1"))
  BUMP = Cutter::Tag.new("v0.4.0")
  LISTED = { "path" => "Gemfile.lock", "kind" => "Gemfile.lock", "name" => "invoice" }.freeze

  private

  def listed(lock, *entries, version: BUMP)
    hold("Gemfile.lock" => lock)
    settings = Cutter::FileSettings.new("version-files" => entries)
    settings.packages.to_a.fetch(0).files_at(github, RELEASED, Cutter::TargetVersions.new(version.version))
  end

  def written(lock, *entries, version: BUMP)
    listed(lock, *entries, version:).files.reduce(lock) { |text, file| file.written(text, version.version) }
  end
end
