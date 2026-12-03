# frozen_string_literal: true

require "test_helper"
require "cutter/github/record_client"
require "support/canned_app"
require "support/client_test_case"

class GitHubRecordClientTagTest < ClientTestCase
  TAGS = "POST #{REPO}/git/tags".freeze
  REFS = "POST #{REPO}/git/refs".freeze

  def setup
    super
    CannedApp.answer(stand_in)
    stand_in.on(TAGS, { sha: "5" * 40 }, 201)
    stand_in.on(REFS, { ref: "refs/tags/v0.4.0" }, 201)
  end

  def test_makes_the_tag_object_with_the_runs_token_and_its_ref_with_the_apps
    tagged = created.to_h { [it.line, it.headers["authorization"]] }

    assert_equal({ TAGS => "Bearer secret-token", REFS => "Bearer #{CannedApp::TOKEN}" }, tagged.slice(TAGS, REFS))
  end

  def test_mints_the_apps_token_once_the_tag_object_is_made
    assert_equal [TAGS, CannedApp::INSTALLATION, CannedApp::TOKENS, REFS], created.map(&:line)
  end

  private

  def created
    recorder = Cutter::GitHub::RecordClient.new(connection, "acme/invoice", "7", app_token("1234", AppKey::PEM))
    recorder.create_tag_with_app("v0.4.0", "4" * 40, "v0.4.0")
    stand_in.requests
  end
end
