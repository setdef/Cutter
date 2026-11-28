# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientUnpublishedTest < ClientTestCase
  DELETE = "DELETE #{REPO}/releases/5".freeze
  UPLOAD = "POST /uploads/5?name=invoice.gem"
  PUBLISH = "PATCH #{REPO}/releases/5".freeze
  NOT_PUBLISHED = "the release v0.4.0 was not published"

  # GitHub deletes a draft, unless a test says it doesn't.
  def setup
    super
    stand_in.on(DELETE, {}, 204)
  end

  def test_deletes_its_draft_when_an_upload_fails
    failure_of(UPLOAD, 500)

    assert_includes sent, DELETE
  end

  def test_deletes_its_draft_when_publishing_it_fails
    failure_of(PUBLISH, 422)

    assert_includes sent, DELETE
  end

  def test_says_the_release_was_not_published_and_its_draft_is_deleted
    assert_equal "GitHub answered 500 to #{UPLOAD}; #{NOT_PUBLISHED}, and its draft is deleted",
                 failure_of(UPLOAD, 500).message
  end

  def test_says_when_its_draft_could_not_be_deleted
    stand_in.on(DELETE, {}, 500)

    assert_equal "GitHub answered 422 to #{PUBLISH}; #{NOT_PUBLISHED}, " \
                 "and its draft could not be deleted; the next run deletes it",
                 failure_of(PUBLISH, 422).message
  end

  private

  def sent = stand_in.requests.map(&:line)

  # Publishes v0.4.0 while GitHub answers `line` with `status`, and returns
  # the error it raises.
  def failure_of(line, status)
    assert_raises(Cutter::GitHub::Error) { publish("invoice.gem", "gem") { stand_in.on(line, {}, status) } }
  end
end
