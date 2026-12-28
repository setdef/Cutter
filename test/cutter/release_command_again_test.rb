# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandAgainTest < ReleaseCommandTestCase
  def test_goes_on_from_the_tag_that_an_earlier_try_made
    held(tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED })
    release

    assert_equal [[], ["v0.4.0"]], [created, github.published.map(&:tag)]
  end

  def test_deletes_the_draft_that_an_earlier_try_left
    held(drafts: { "v0.4.0" => [41] })
    release
    requests = github.requests

    assert_operator requests.index(:discard_drafts), :<, requests.index(github.published.first)
  end

  def test_publishes_nothing_twice
    held(tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED }, releases: %w[v0.3.2 v0.4.0])
    release

    assert_equal [[], [], "true"], [created, github.published, outputs.fetch("published")]
  end
end
