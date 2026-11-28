# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleaseRenamedTest < ReleaseTestCase
  def setup
    github_with(jobs: PASSED, renames: { "invoice-0.4.0.gem" => "invoice.0.4.0.gem" })
    publish("v0.4.0")
  end

  def test_lists_each_file_in_the_checksums_under_the_name_github_stored_it_by
    assert_match(/\A\h{64}  invoice\.0\.4\.0\.gem\n\z/, github.published.fetch(0).assets["SHA256SUMS"])
  end
end
