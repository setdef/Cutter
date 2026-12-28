# frozen_string_literal: true

require "test_helper"
require "support/npm_channel_test_case"

class NpmAccountReleaseRunsTest < NpmChannelTestCase
  NONE = "GitHub has no release of acme/invoice yet, and npm trusts a workflow only for a package that it has; " \
         "release a version, then run this again"

  def test_takes_the_run_of_a_tag_that_a_person_pushed
    unpublished
    release.out("v1.0.0", "Release 1.0.0")
    hub.say("api --method GET repos/acme/invoice/actions/runs?event=push&branch=v1.0.0",
            '{"workflow_runs":[{"id":88}]}')
    connect

    assert_includes hub.asked.grep(/download/).last, "run download 88 "
  end

  def test_stops_when_github_shows_no_run_of_a_persons_tag
    release.out("v1.0.0", "Release 1.0.0")
    hub.say("api --method GET repos/acme/invoice/actions/runs?event=push&branch=v1.0.0", '{"workflow_runs":[]}')
    npm_has("invoice" => nil)

    assert_equal "GitHub shows no run that released v1.0.0", refusal
  end

  def test_stops_before_the_first_release
    hub.say("api --method GET repos/acme/invoice/releases?per_page=100", "[]")

    assert_equal NONE, refusal
  end

  def test_stops_when_the_artifact_is_gone
    assert_match(/\Acan't get the artifact npm-packages of the run that released v0\.4\.0, .*: no valid artifacts/,
                 refusal)
  end

  private

  def unpublished(**stated)
    # The run of the newest release built invoice, which npm doesn't have.
    npm_has("invoice" => nil)
    built({ name: "invoice", **stated })
  end

  def refusal = assert_raises(Cutter::CommandLine::Refusal) { plan }.message
end
