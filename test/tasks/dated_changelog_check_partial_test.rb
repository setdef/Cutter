# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckPartialTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")
  THIRD = EDITED.entry("A third.")
  ADVICE = /\ACan't check the changelog: this repository is a partial clone and lacks .*`filter`.*`fetch-depth: 0`/

  def test_advises_a_full_clone_when_a_partial_clone_lacks_the_changelog_the_check_reads
    assert_match ADVICE, raised_message(PLAIN, EDITED)
  end

  def test_advises_a_full_clone_when_a_partial_clone_lacks_what_a_revert_is_made_from
    revert = StreamCommit.reverting(1, PLAIN)

    assert_match ADVICE, raised_message(PLAIN, EDITED, THIRD, revert, holding: "HEAD^")
  end

  def test_finds_the_problem_of_a_commit_that_a_partial_clone_holds_every_changelog_for
    problems = ChangelogRepository.of(PLAIN, EDITED) { it.copy.partial("blob:none", holding: "HEAD^").problems }

    assert_equal 1, problems.size
  end

  def test_finds_a_revert_that_git_cannot_make_in_a_partial_clone_that_holds_every_changelog
    commits = [PLAIN, EDITED, THIRD, StreamCommit.reverting(1, PLAIN)]

    assert_equal 1, ChangelogRepository.of(*commits) { it.copy.partial("blob:limit=1m").problems }.size
  end

  private

  def raised_message(*commits, holding: nil)
    ChangelogRepository.of(*commits) do |repository|
      assert_raises(RuntimeError) { repository.copy.partial("blob:none", holding:).problems }.message
    end
  end
end
