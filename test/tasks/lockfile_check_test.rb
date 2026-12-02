# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "tasks/lockfile_check"

class LockfileCheckTest < Minitest::Test
  def test_finds_no_problem_when_the_lockfile_matches_the_index
    in_repository { |directory| assert_nil LockfileCheck.new(directory).problem }
  end

  def test_finds_a_lockfile_changed_since_the_index
    in_repository do |directory|
      File.write(File.join(directory, "Gemfile.lock"), "rewritten\n")

      assert_match(/run `bundle install` and stage Gemfile\.lock/, LockfileCheck.new(directory).problem)
    end
  end

  def test_finds_no_problem_once_the_changed_lockfile_is_staged
    in_repository do |directory|
      File.write(File.join(directory, "Gemfile.lock"), "rewritten\n")
      git(directory, "add", "Gemfile.lock")

      assert_nil LockfileCheck.new(directory).problem
    end
  end

  def test_stops_with_gits_error_when_git_cannot_compare_the_lockfile
    Dir.mktmpdir do |directory|
      missing = File.join(directory, "missing")

      assert_match(/\Agit diff failed in #{Regexp.escape(missing)}: .*missing/,
                   assert_raises(RuntimeError) { LockfileCheck.new(missing).problem }.message)
    end
  end

  private

  def in_repository
    Dir.mktmpdir do |directory|
      git(directory, "init", "--quiet")
      File.write(File.join(directory, "Gemfile.lock"), "locked\n")
      git(directory, "add", "Gemfile.lock")
      yield directory
    end
  end

  def git(directory, *)
    system("git", *, chdir: directory, exception: true)
  end
end
