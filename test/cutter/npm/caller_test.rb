# frozen_string_literal: true

require "test_helper"
require "cutter/npm/caller"
require "cutter/npm/unready"

class NpmCallerTest < Minitest::Test
  RUN = { "GITHUB_REPOSITORY" => "acme/invoice",
          "GITHUB_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/tags/invoice/v0.4.0" }.freeze

  def test_names_the_workflow_that_npm_compares
    assert_equal "ci.yml of acme/invoice", Cutter::Npm::Caller.from(RUN).to_s
  end

  def test_publishes_nothing_without_node
    assert_equal ["no Node.js"], Cutter::Npm::Unready.new("no Node.js").load([], nil).problems.map(&:to_s)
  end
end
