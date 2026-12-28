# frozen_string_literal: true

require "test_helper"
require "support/rubygems_step_test_case"

class GemReleaseTest < RubyGemsStepTestCase
  def test_files_an_issue_for_a_tag_with_no_published_release
    assert_equal "::warning::Cutter can't publish v1.2.0 to RubyGems.org: GitHub has no published release of v1.2.0",
                 warning({})
  end

  def test_files_an_issue_for_a_release_with_no_gem
    assert_equal "::warning::Cutter can't publish v1.2.0 to RubyGems.org: the release v1.2.0 has no file whose name " \
                 "ends in .gem", warning({ "v1.2.0" => { "SHA256SUMS" => "sums" } })
  end

  def test_files_an_issue_for_a_gem_of_another_version
    registry = FakeRegistry.new

    assert_equal ["::warning::Cutter can't publish v1.2.0 to RubyGems.org: invoice-1.1.0.gem is named for no gem of " \
                  "1.2.0", []], [warning({ "v1.2.0" => { "invoice-1.1.0.gem" => "old" } }, registry), registry.pushed]
  end

  def test_files_an_issue_when_github_fails
    assert_equal "::warning::Cutter can't publish v1.2.0 to RubyGems.org: GitHub answered 502 to GET /releases",
                 warning({ "v1.2.0" => Cutter::GitHub::Error.new("GitHub answered 502 to GET /releases") })
  end

  def test_reads_a_packages_tag
    assert_equal "invoice/v1.2.0", Cutter::GemRelease.of("invoice/v1.2.0", step).to_s
  end

  def test_reads_the_version_of_a_tag_without_the_v
    tags = %w[11.2.0 invoice/1.2.0 invoice-1.2.0]

    assert_equal(tags, tags.map { Cutter::GemRelease.of(it, step).to_s })
  end

  def test_refuses_a_tag_that_cutter_releases_no_version_by
    %w[../v1.2.0 v1.2 invoice/.hidden/v1.2.0 v1.2.0/x].each do |tag|
      assert_raises(ArgumentError) { Cutter::GemRelease.of(tag, step) }
    end
  end

  private

  def warning(github, registry = FakeRegistry.new)
    run_step(github, registry)
    out.string.lines.grep(/::warning::/).first.chomp
  end
end
