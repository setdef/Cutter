# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "support/stable_repository"

class StableBranchTest < Minitest::Test
  RELEASED = StableRepository::RELEASED
  TAGGED = StableRepository::TAGGED

  def initialize(name)
    super
    @github = nil
  end

  def test_is_due_for_the_highest_release
    assert_predicate stable, :due?
  end

  def test_is_due_for_the_first_stable_release
    assert_predicate stable("v1.0.0", tags: { "v0.9.0" => RELEASED, "v1.0.0" => TAGGED }), :due?
  end

  def test_is_not_due_for_a_0_x_y_release
    refute_predicate stable("v0.4.0", tags: { "v0.3.2" => RELEASED, "v0.4.0" => TAGGED }), :due?
  end

  def test_is_not_due_below_a_higher_published_release
    refute_predicate stable("v1.0.1", tags: { "v1.0.1" => TAGGED, "v1.1.0" => RELEASED }, releases: %w[v1.1.0]), :due?
  end

  def test_is_due_below_a_higher_tag_that_github_has_no_release_of
    assert_predicate stable(tags: { "v1.1.0" => TAGGED, "v1.2.0" => RELEASED }), :due?
  end

  def test_is_not_due_for_a_packages_release
    package = Cutter::Package.new("invoice/", "CHANGELOG.md")
    github = FakeGitHub.new(tags: { "invoice/v1.1.0" => TAGGED }, releases: %w[invoice/v1.1.0])

    refute_predicate StableRepository.stable(github, "invoice/v1.1.0", package), :due?
  end

  def test_lags_when_stable_points_at_another_commit
    assert_predicate stable(stable: RELEASED), :lags?
  end

  def test_lags_when_there_is_no_stable
    assert_predicate stable, :lags?
  end

  def test_does_not_lag_when_stable_points_at_the_commit
    refute_predicate stable(stable: TAGGED), :lags?
  end

  def test_asks_where_stable_points_only_when_it_is_due
    stable("v0.4.0", tags: { "v0.4.0" => TAGGED }).lags?

    assert_empty @github.requests
  end

  private

  def stable(name = "v1.1.0", **held)
    @github = FakeGitHub.new(**StableRepository::HELD, **held)
    StableRepository.stable(@github, name)
  end
end
