# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepCutTest < CarryStepTestCase
  V112 = "2" * 40

  def setup = hold(tags: { "v1.1.1" => "1" * 40, "v1.1.2" => V112, "v1.2.0" => V110 }, tips: {}, branches: {})

  def test_cuts_the_line_of_the_minor_before_from_its_newest_tag_and_starts_ci_there
    assert_equal "Cut release/1.1 from 2222222, and started ci.yml there.\n", published("v1.2.0").last
    assert_equal [FakeLines::Pointed.new("release/1.1", V112, :run), FakeLines::Started.new("ci.yml", "release/1.1")],
                 github.requests
  end

  def test_cuts_with_the_apps_token_where_the_workflow_files_differ
    hold(tags: { "v1.1.2" => V112, "v1.2.0" => V110 }, tips: {}, branches: {}, differing: true, apps: [:app])

    published("v1.2.0")

    assert_equal [FakeLines::Pointed.new("release/1.1", V112, :app)], github.requests
  end

  def test_cuts_nothing_without_an_app_where_the_workflow_files_differ
    hold(tags: { "v1.1.2" => V112, "v1.2.0" => V110 }, tips: {}, branches: {}, differing: true)

    assert_match(%r{so Cutter cut no release/1.1: give the release workflow a GitHub App}, published("v1.2.0").last)
    assert_empty github.requests
  end

  def test_cuts_nothing_after_a_release_before_the_first_stable_one
    hold(tags: { "v0.9.0" => V112, "v2.0.0" => V110 }, tips: {}, branches: {})

    assert_equal [0, ""], published("v2.0.0")
  end

  def test_cuts_nothing_with_no_release_before
    hold(tags: { "v1.2.0" => V110 }, tips: {}, branches: {})

    assert_equal [0, ""], published("v1.2.0")
  end

  def test_cuts_nothing_for_a_patch
    assert_equal [0, ""], published("v1.1.2", V112)
  end
end
