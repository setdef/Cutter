# frozen_string_literal: true

require "test_helper"
require "cutter/folder"
require "cutter/rubygems/catalog"
require "cutter/rubygems/preview"
require "cutter/step"
require "stringio"
require "support/artifact_folder"
require "support/built_gem_file"
require "support/rubygems_api_test_case"
require "support/step_environment"

class RubyGemsPreviewTest < RubyGemsApiTestCase
  VERSIONS = "GET /api/v1/versions/invoice.json"
  GEM = BuiltGemFile.of("invoice", "1.2.0").freeze
  UNKNOWN = "RubyGems.org doesn't have invoice yet. Once GitHub has a release with it, run " \
            "`cutter connect rubygems invoice`, which publishes it."

  def test_says_which_gems_it_would_publish_and_which_rubygems_has
    stand_in.on(VERSIONS, [{ "number" => "1.2.0", "platform" => "ruby" }])

    assert_equal ["RubyGems.org has invoice-1.2.0.gem already.",
                  "Cutter would publish invoice-1.2.0-x86_64-linux.gem to RubyGems.org."],
                 preview("invoice-1.2.0.gem" => GEM, "linux/invoice-1.2.0-x86_64-linux.gem" => GEM, "notes.txt" => "")
  end

  def test_asks_rubygems_once_for_a_gem_and_publishes_nothing
    stand_in.on(VERSIONS, [])
    preview("invoice-1.2.0.gem" => GEM, "invoice-1.2.0-x86_64-linux.gem" => GEM)

    assert_equal [VERSIONS], stand_in.requests.map(&:line)
  end

  def test_gives_the_command_for_a_gem_that_rubygems_doesnt_have
    stand_in.says(VERSIONS, 404, "This rubygem could not be found.")

    assert_equal ["Cutter would publish invoice-1.2.0.gem to RubyGems.org.", UNKNOWN],
                 preview("invoice-1.2.0.gem" => GEM)
  end

  def test_says_that_the_artifact_holds_no_gem
    assert_equal [untold(Cutter::RubyGems::BuiltGem::NONE)], preview({})
  end

  def test_says_what_keeps_it_from_telling
    assert_equal [untold("invoice-1.2.0.gem is no gem that RubyGems can read")], preview("invoice-1.2.0.gem" => "text")
  end

  def test_asks_nothing_for_a_name_that_no_gem_can_have
    assert_equal [untold("a.gem states a name that no gem can have")],
                 preview("a.gem" => BuiltGemFile.of("../invoice", "1.2.0"))
  end

  private

  def untold(problem) = "Cutter can't tell what it would publish to RubyGems.org: #{problem}"

  def preview(files)
    ArtifactFolder.open(files) { summary(Cutter::Folder.new(it)) }
  end

  def summary(folder) = StepEnvironment.open({}) { shown(folder, it) }

  def shown(folder, env)
    step = Cutter::Step.new(env, StringIO.new)
    Cutter::RubyGems::Preview.new(Cutter::RubyGems::Catalog.new(api), step).show(folder)
    File.readlines(env.fetch("GITHUB_STEP_SUMMARY"), chomp: true)
  end
end
