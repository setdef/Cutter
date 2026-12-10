# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientPublishPrereleaseTest < ClientTestCase
  def test_creates_the_draft_as_a_prerelease_when_told_to
    publish("invoice-0.4.0.gem", "gem bytes", prerelease: true)

    assert_equal({ "tag_name" => "v0.4.0", "name" => "Invoice 0.4.0", "body" => "### Added\n\n- Reads CSV.\n",
                   "draft" => true, "prerelease" => true }, request(0).json)
  end

  def test_sets_no_prerelease_mark_on_any_other_release
    publish("invoice-0.4.0.gem", "gem bytes")

    assert_equal %w[tag_name name body draft], request(0).json.keys
  end
end
