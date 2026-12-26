# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"

class InitSchemaTest < InitWorkflowsTestCase
  def test_pins_the_schema_at_the_tag_the_workflows_pin
    workflow("ci.yml", RELEASE.gsub("#{CALLED} # v0.8.3", "v0.8.3"))

    assert_equal SCHEMA.sub(PIN, "v0.8.3"), init.last.lines.first
  end

  def test_pins_the_schema_where_it_pins_cutter_when_the_workflows_pin_two_releases
    workflow("ci.yml", RELEASE.sub("version.yml@#{CALLED}", "version.yml@v0.8.3"))

    assert_equal SCHEMA, init.last.lines.first
  end

  def test_pins_the_schema_where_it_pins_cutter_when_the_workflows_pin_a_branch
    workflow("ci.yml", RELEASE.gsub("#{CALLED} # v0.8.3", "trunk"))

    assert_equal SCHEMA, init.last.lines.first
  end
end
