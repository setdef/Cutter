# frozen_string_literal: true

require "test_helper"
require "json"
require "tmpdir"
require "support/canned_release"
require "support/child_ruby"
require "support/github_stand_in"
require "support/largest_settings"
require "support/step_environment"

class VersionSettingsExecutableTest < Minitest::Test
  EXE = File.expand_path("../../exe/version", __dir__)
  SETTINGS = "packages:\n  - prefix: invoice/\n    changelog: gems/invoice/CHANGELOG.md\n"

  def self.recorded(stand_in, settings = SETTINGS)
    stand_in.raw("GET #{CannedRelease::REPO}/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}", settings)
    Dir.mktmpdir { execute(stand_in.url, File.join(it, "version.json")) }
  end

  def self.execute(url, record)
    variables = { "GITHUB_API_URL" => url, "GITHUB_REF_NAME" => "invoice/v0.4.0", "CUTTER_VERSION_RECORD" => record,
                  "CUTTER_WORKFLOW_SHA" => "c0ffee0#{'0' * 33}" }
    StepEnvironment.open(variables) do |env|
      ChildRuby.capture(env, EXE, stdin_data: "secret-token")
      JSON.parse(File.read(record))
    end
  end

  # One run serves every test, since it gives the same result each time.
  RECORD = GitHubStandIn.open { recorded(it) }

  def test_names_a_tag_by_the_packages_the_settings_file_gives
    assert_equal ["invoice/v0.4.0"], RECORD.fetch("tags")
  end

  def test_records_the_packages_the_settings_file_gives
    assert_equal "invoice/ gems/invoice/CHANGELOG.md", RECORD.fetch("packages")
  end

  def test_reads_the_whole_of_the_largest_settings_file_through_githubs_api
    record = GitHubStandIn.open { self.class.recorded(it, LargestSettings.ending(SETTINGS)) }

    assert_equal "invoice/ gems/invoice/CHANGELOG.md", record.fetch("packages")
  end
end
