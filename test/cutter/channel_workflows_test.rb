# frozen_string_literal: true

require "test_helper"
require "yaml"

class ChannelWorkflowsTest < Minitest::Test
  FOLDER = File.expand_path("../../.github/workflows", __dir__)
  WORKFLOWS = %w[homebrew npm rubygems].to_h { [it, YAML.safe_load_file(File.join(FOLDER, "#{it}.yml"))] }.freeze
  PERMISSIONS = { "contents" => "read", "id-token" => "write", "issues" => "write" }.freeze

  # The channels that take a deploy key in place of the job's ID token.
  KEYED = %w[homebrew].freeze

  def test_ask_for_the_id_token_and_no_more_than_they_need
    asked = WORKFLOWS.to_h { |name, workflow| [name, workflow.dig("jobs", name, "permissions")] }

    assert_equal [PERMISSIONS], asked.except(*KEYED).values.uniq
    assert_equal [PERMISSIONS.except("id-token")], asked.slice(*KEYED).values.uniq
  end

  def test_give_no_permission_outside_the_job
    assert_equal([{}], WORKFLOWS.values.map { it["permissions"] }.uniq)
  end

  def test_name_the_environment_a_caller_gives_and_create_no_deployment_for_it
    WORKFLOWS.each do |name, workflow|
      assert_equal({ "name" => "${{ inputs.environment }}", "deployment" => false },
                   workflow.dig("jobs", name, "environment"), name)
    end
  end

  def test_give_the_environment_no_name_by_default
    defaults = WORKFLOWS.values.map { it[true].dig("workflow_call", "inputs", "environment", "default") }

    assert_equal [""], defaults.uniq
  end
end
