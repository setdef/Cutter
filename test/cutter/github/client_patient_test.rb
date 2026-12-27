# frozen_string_literal: true

require "test_helper"
require "support/limited_test_case"

class GitHubClientPatientTest < LimitedTestCase
  UPLOAD = "POST /uploads/5?name=SHA256SUMS"

  def test_publishes_a_release_whose_upload_github_refused_for_a_while
    canned.publishing("SHA256SUMS")
    stand_in.give(UPLOAD, GitHubStandIn::Answer.new(429, "{}", { "Retry-After" => "3" }))
    publish_past(waits)

    assert_equal [[3], %w[POST POST PATCH]], [waited, stand_in.requests.last(3).map(&:verb)]
  end

  private

  def spend(seconds)
    super
    stand_in.on(UPLOAD, { name: "SHA256SUMS" }, 201)
  end

  def publish_past(waits)
    # The client asks its connection for the patient one.
    connection.define_singleton_method(:patient) { super(waits) }
    client.publish_release(tag: "v0.4.0", page: PAGE, assets: {}) { { "SHA256SUMS" => "" } }
  end
end
