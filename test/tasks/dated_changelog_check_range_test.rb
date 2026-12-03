# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckRangeTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")
  LATER = EDITED.pending("- Another.")

  def test_checks_every_commit_that_origin_trunk_lacks
    ChangelogRepository.of(PLAIN, EDITED, LATER, trunk: 0) { |repository| assert_equal 1, repository.problems.size }
  end

  def test_names_each_commit_that_origin_trunk_lacks
    ChangelogRepository.of(PLAIN, EDITED, EDITED.entry("A first."), trunk: 0) do |repository|
      assert_equal(repository.shorts.drop(1), repository.problems.map { it[0, 7] })
    end
  end

  def test_checks_only_the_tip_when_origin_trunk_is_at_the_tip
    ChangelogRepository.of(PLAIN, EDITED, LATER, trunk: 2) { |repository| assert_empty repository.problems }
  end

  def test_checks_only_the_tip_when_the_repository_has_no_origin_trunk
    ChangelogRepository.of(PLAIN, EDITED, LATER) { |repository| assert_empty repository.problems }
  end

  def test_checks_a_commit_from_a_worktree_of_the_repository
    ChangelogRepository.of(PLAIN, EDITED, trunk: 0) do |repository|
      assert_equal 1, repository.copy.worktree.problems.size
    end
  end
end
