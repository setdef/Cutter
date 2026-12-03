# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckShallowTest < Minitest::Test
  PLAIN = ChangelogFixture.new

  def test_checks_a_shallow_clone_that_holds_the_commits_parent
    ChangelogRepository.of(PLAIN, PLAIN.entry("A beginning.")) do |repository|
      assert_equal 1, repository.copy.shallow(2).problems.size
    end
  end

  def test_stops_in_a_shallow_clone_that_lacks_the_commits_parent
    assert_match(/\ACan't compare \h{7} with its parent: this repository is shallow and lacks it\. /, shallow_message)
  end

  def test_says_how_to_fetch_the_whole_history_of_a_shallow_clone
    assert_match(/`fetch-depth: 0`.*`git fetch --unshallow`/, shallow_message)
  end

  def test_does_not_advise_a_depth_that_a_revert_can_outrun
    refute_match(/fetch-depth: 2|--deepen/, shallow_message)
  end

  def test_stops_with_gits_error_when_git_cannot_read_the_folder
    Dir.mktmpdir do |folder|
      missing = File.join(folder, "missing")
      error = assert_raises(RuntimeError) { CheckedFolder.new(missing).problems }

      assert_match(/\Agit log failed in #{Regexp.escape(missing)}: .*missing/, error.message)
    end
  end

  private

  def shallow_message
    ChangelogRepository.of(PLAIN, PLAIN) do |repository|
      assert_raises(RuntimeError) { repository.copy.shallow(1).problems }.message
    end
  end
end
