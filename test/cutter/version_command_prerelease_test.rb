# frozen_string_literal: true

require "test_helper"
require "support/version_test_case"

class VersionCommandPrereleaseTest < VersionTestCase
  RELEASED = InvoiceRepository::RELEASED

  def test_names_the_next_pre_release_for_a_breaking_entry_from_1_0_0_on
    hold("breaking: pre-release\n")
    run_with(TRUNK)

    assert_includes outputs, "tag=v2.0.0-beta.1\n"
  end

  def test_names_the_major_version_by_default
    hold("breaking: auto-release\n")
    run_with(TRUNK)

    assert_includes outputs, "tag=v2.0.0\n"
  end

  def test_names_the_published_pre_release_on_the_commit
    hold("breaking: pre-release\n", tags: { "v2.0.0-beta.1" => SHA }, releases: ["v2.0.0-beta.1"])
    run_with(TRUNK)

    assert_includes outputs, "tag=v2.0.0-beta.1\n"
  end

  private

  def hold(text, tags: {}, releases: [])
    files = InvoiceRepository::HELD.fetch(:files).merge([".config/cutter.yml", SHA] => text)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, tags: { "v1.4.0" => RELEASED, **tags },
                                                        releases: ["v1.4.0", *releases], files:)
  end
end
