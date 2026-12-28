# frozen_string_literal: true

require "test_helper"
require "json"
require "yaml"
require "cutter/build_cop/input_settings"
require "cutter/file_settings"

class BuildCopFileSettingsDefaultsTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)
  KEYS = %w[branches per-push-workflow days].freeze
  INPUTS = YAML.safe_load_file(File.join(ROOT, ".github/workflows/build-cop.yml"))
               .fetch(true).fetch("workflow_call").fetch("inputs").freeze
  PROPERTIES = JSON.parse(File.read(File.join(ROOT, "schema/cutter.schema.json")))
                   .fetch("properties").fetch("build-cop").fetch("properties").freeze

  def test_takes_for_a_key_the_file_leaves_out_the_default_of_the_input_it_replaces
    branches, *others = KEYS.map { INPUTS.fetch(it).fetch("default") }
    guarded = Cutter::BuildCop::InputSettings.new({ "CUTTER_BRANCHES" => branches }).branches

    assert_equal [guarded, *others], given
  end

  def test_publishes_in_the_schema_the_default_the_file_takes
    branches, *others = KEYS.map { PROPERTIES.fetch(it).fetch("default") }

    assert_equal given, [branches.join(" "), *others]
  end

  private

  def given
    settings = Cutter::FileSettings.new("build-cop" => {}).build_cop
    %i[branches per_push_workflow days].map { settings.public_send(it) }
  end
end
