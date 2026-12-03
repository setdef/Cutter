# frozen_string_literal: true

require "test_helper"
require "digest"
require "support/canned_release"
require "support/release_run"

class ReleaseExecutableTest < Minitest::Test
  REPO = CannedRelease::REPO
  PUBLISHING = ["POST #{REPO}/releases", "POST /uploads/5?name=invoice-0.4.0.gem", "POST /uploads/5?name=SHA256SUMS",
                "PATCH #{REPO}/releases/5"].freeze
  JOBS = %r{^Cutter: GET http://127\.0\.0\.1:\d+#{REPO}/actions/runs/7/jobs\?filter=latest&per_page=100$}

  def test_succeeds_for_an_annotated_tag_whose_run_passed
    assert_equal 0, ReleaseRun.of("tag").status
  end

  def test_publishes_a_draft_with_the_gem_and_its_checksums
    assert_equal PUBLISHING, ReleaseRun.of("tag").publishing
  end

  def test_writes_the_changelogs_new_entries_as_the_releases_notes
    draft = ReleaseRun.of("tag").requests.find { it.line == "POST #{REPO}/releases" }

    assert_match(/\A### Added\n\n- `invoice export` writes a CSV file\.\n\n### Changed\n/, draft.json["body"])
  end

  def test_publishes_checksums_for_the_artifacts_files
    assert_equal "#{Digest::SHA256.hexdigest('gem')}  invoice-0.4.0.gem\n", ReleaseRun.of("tag").upload("SHA256SUMS")
  end

  def test_says_what_it_requests
    assert_match JOBS, ReleaseRun.of("tag").err
  end

  def test_never_writes_the_token
    refute_includes ReleaseRun.of("tag").output, "secret-token"
  end

  def test_fails_on_a_lightweight_tag
    assert_equal 1, ReleaseRun.of("commit").status
  end

  def test_says_why_it_stopped_as_an_error_annotation
    assert_equal "::error::v0.4.0 is a lightweight tag; push an annotated tag (git tag -a)\n",
                 LogLines.annotations(ReleaseRun.of("commit").out)
  end

  def test_publishes_nothing_once_it_stopped
    assert_equal ["GET"], ReleaseRun.of("commit").methods_used
  end
end
