# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "cutter/project"
require "cutter/release_lines"
require "cutter/version"
require "support/fake_lines"

class ReleaseLinesTest < Minitest::Test
  TIP = "a" * 40
  TIPS = { "release/0.9" => TIP, "release/1.0" => TIP, "release/1.1" => TIP, "release/1.2" => TIP,
           "release/notes" => TIP, "invoice/release/1.0" => TIP }.freeze

  def initialize(name)
    super
    @github = FakeLines.new(tips: TIPS)
  end

  def test_lists_the_lines_from_1_0_below_the_minor_of_a_release
    assert_equal %w[release/1.0 release/1.1], branches(Cutter::Project.new("CHANGELOG.md"), "1.2.0")
  end

  def test_lists_no_line_of_the_released_minor_or_after_it
    assert_equal %w[release/1.0], branches(Cutter::Project.new("CHANGELOG.md"), "1.1.3")
  end

  def test_lists_a_packages_lines_by_its_prefix
    assert_equal %w[invoice/release/1.0], branches(Cutter::Package.new("invoice/", "CHANGELOG.md"), "2.0.0")
  end

  private

  def branches(project, version)
    Cutter::ReleaseLines.new(@github, project).below(Cutter::Version.parse(version)).map(&:branch)
  end
end
