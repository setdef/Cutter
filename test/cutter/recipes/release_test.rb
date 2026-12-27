# frozen_string_literal: true

require "test_helper"
require "support/invoice_release"

class RecipesReleaseTest < Minitest::Test
  def test_refuses_a_file_that_github_gives_no_digest_of
    file = Cutter::GitHub::ReleaseFile.new("invoice.zip", "invoice.zip", nil)
    release = Cutter::Recipes::Release.new("acme/invoice", "v1.3.0", [file])

    assert_equal "GitHub gives no SHA-256 of invoice.zip",
                 assert_raises(Cutter::Unpublishable) { release.digest("invoice.zip") }.message
  end

  # GitHub writes each space of a file's name as a period.
  FOLLOWED = %w[a-%s.zip Invoice.Setup.%s.x64.exe invoice.win64.%s.7z x86_64.%s.64bit.zip v%s v%s.exe].freeze
  LONGER = %w[a-11.2.0.zip a-1.2.01.zip a.4.1.2.0.zip a-v4.1.2.0.zip app_4.1.2.0 a-1.2.0.4.zip a-1.2.0.4].freeze

  RENAMED = ->(name) { InvoiceRelease.of("v1.3.0").renamed(name, Cutter::Version.parse("1.2.0")) }

  def test_renames_the_version_in_a_files_name
    before, after = %w[1.2.0 1.3.0].map { |version| FOLLOWED.map { format(it, version) } }

    assert_equal(after, before.map(&RENAMED))
  end

  STATED = ->(name) { InvoiceRelease.of("v1.3.0").names_version?(name) }

  def test_finds_the_version_that_a_name_states
    names = [*FOLLOWED, "invoice.kit.%s"].map { format(it, "1.3.0") }

    assert_equal(names, names.select(&STATED))
    assert_empty(%w[a-11.3.0 a.4.1.3.0 a-1.3.0.4].select(&STATED))
  end

  def test_leaves_a_longer_number_that_the_version_is_within
    assert_equal(LONGER, LONGER.map(&RENAMED))
  end
end
