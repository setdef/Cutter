# frozen_string_literal: true

require "test_helper"
require "cutter/trigger"
require "yaml"

class ReleaseWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze
  CALL = WORKFLOW.fetch(true).fetch("workflow_call")
  JOB = WORKFLOW.fetch("jobs").fetch("release")
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }.freeze
  # Holds in a run of an event that Cutter releases for.
  RELEASING = "(#{Cutter::Trigger::EVENTS.map { "github.event_name == '#{it}'" }.join(' || ')})".freeze
  # The steps that run Cutter's Ruby with a token.
  OWN = STEPS.values_at("Release", "Backport fixes").freeze

  def test_takes_the_artifact_and_the_app_and_no_other_input
    assert_equal({ "artifact" => [false, ""], "app-id" => [false, ""], "app-environment" => [false, ""] },
                 CALL.fetch("inputs").transform_values { it.values_at("required", "default") })
  end

  def test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_out_of_its_environment
    scripts = %w[release carry].map do |name|
      "printf '%s\\n%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_APP_PRIVATE_KEY\" | " \
        "env -u CUTTER_GITHUB_TOKEN -u CUTTER_APP_PRIVATE_KEY ruby cutter/exe/#{name}"
    end

    assert_equal(scripts, OWN.map { it.fetch("run") })
  end

  def test_gives_each_step_the_default_branchs_name_the_app_and_leave_to_file_issues
    given = ["${{ github.event.repository.default_branch }}", "${{ inputs.app-id }}", "true"]

    assert_equal([given] * 2,
                 OWN.map { it.fetch("env").values_at("CUTTER_DEFAULT_BRANCH", "CUTTER_APP_ID", "CUTTER_ISSUES") })
  end

  def test_keeps_every_run_that_may_release_in_one_group_and_cancels_none
    group = JOB.fetch("concurrency")

    assert_match(/\|\| 'cutter-release' \}\}\z/, group.fetch("group"))
    assert_equal [false, "max"], group.values_at("cancel-in-progress", "queue")
  end

  def test_downloads_the_files_only_when_the_caller_gave_an_artifact
    # With neither a name nor a pattern, the action takes every artifact.
    assert_match(/ && inputs\.artifact != ''\z/, STEPS.fetch("Download the files for the release").fetch("if"))
  end

  def test_tells_its_caller_that_it_published_nothing_when_the_release_step_didnt_run
    assert_equal ["${{ steps.release.outputs.published || 'false' }}", "${{ steps.release.outputs.releases || '{}' }}"],
                 JOB.fetch("outputs").values_at("published", "releases")
  end

  def test_backports_after_a_release_and_in_a_run_of_a_release_branch
    assert_equal "steps.release.outputs.published == 'true' || #{RELEASING} && " \
                 "github.ref_type == 'branch' && contains(github.ref_name, 'release/')", OWN.last.fetch("if")
  end

  def test_keeps_a_run_that_releases_nothing_by_its_event_from_the_apps_key_and_its_environment
    assert_equal ["${{ #{RELEASING} && secrets.app-private-key || '' }}",
                  "${{ #{RELEASING} && inputs.app-environment || '' }}"],
                 [OWN.first.fetch("env").fetch("CUTTER_APP_PRIVATE_KEY"), JOB.fetch("environment").fetch("name")]
  end

  def test_keeps_a_run_that_releases_nothing_by_its_event_out_of_the_releases_group
    assert_includes JOB.fetch("concurrency").fetch("group"),
                    "!#{RELEASING} || startsWith(github.ref_name, 'bisect/')"
  end

  def test_downloads_nothing_in_a_run_that_releases_nothing_by_its_event
    downloads = STEPS.values_at("Download what the prepare job made", "Download the files for the release")

    assert_equal([true, true], downloads.map { it.fetch("if").start_with?("#{RELEASING} && ") })
  end
end
