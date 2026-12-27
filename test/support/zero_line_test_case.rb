# frozen_string_literal: true

require "support/untagged_test_case"
require "support/zero_line"

class ZeroLineTestCase < UntaggedTestCase
  def initialize(name)
    super
    # The line a passing run is for, by default release/0.11 with a fix that
    # no release has.
    @line = ZeroLine.new
  end

  private

  def run_persons_tag(tag, held)
    # The run for a tag a person pushes on the run's commit, where `held` is
    # what the FakeGitHub holds before it.
    @github = FakeGitHub.new(jobs: PASSED, **held, tags: { **held.fetch(:tags), tag => SHA })
    run_with("GITHUB_REF_NAME" => tag)
  end

  def run_line(tag, **state)
    @github = FakeGitHub.new(jobs: PASSED, **@line.held, **state)
    packages = @line.packages
    run_untagged({ "GITHUB_REF_NAME" => @line.branch, "CUTTER_PACKAGES" => packages },
                 record: { tags: [tag], packages: })
  end
end
