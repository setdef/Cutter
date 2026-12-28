# frozen_string_literal: true

require "test_helper"
require "cutter/trigger"
require "yaml"

class ReleaseWorkflowEventsTest < Minitest::Test
  JOB = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
            .fetch("jobs").fetch("release").freeze
  STEPS = JOB.fetch("steps").to_h { [it["name"], it] }.freeze
  # Holds in a run of an event that Cutter releases for.
  RELEASING = "(#{Cutter::Trigger::EVENTS.map { "github.event_name == '#{it}'" }.join(' || ')})".freeze

  def test_keeps_another_events_run_from_the_apps_key
    assert_equal "${{ #{RELEASING} && secrets.app-private-key || '' }}",
                 STEPS.fetch("Release").fetch("env").fetch("CUTTER_APP_PRIVATE_KEY")
  end

  def test_keeps_another_events_run_from_the_apps_environment
    assert_equal "${{ #{RELEASING} && inputs.app-environment || '' }}", JOB.fetch("environment").fetch("name")
  end

  def test_keeps_another_events_run_out_of_the_releases_group
    assert_includes JOB.fetch("concurrency").fetch("group"),
                    "!#{RELEASING} || startsWith(github.ref_name, 'bisect/')"
  end

  def test_downloads_nothing_in_another_events_run
    downloads = STEPS.values_at("Download what the prepare job made", "Download the files for the release")

    assert_equal([true, true], downloads.map { it.fetch("if").start_with?("#{RELEASING} && ") })
  end
end
