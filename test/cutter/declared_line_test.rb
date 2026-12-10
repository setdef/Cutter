# frozen_string_literal: true

require "test_helper"
require "cutter/declared_line"
require "support/fake_github"
require "support/lockfiles"

class DeclaredLineTest < Minitest::Test
  SHA = FakeGitHub::COMMIT
  # Outfit's pin of Ruby's source, as runtime/sources.yml states it.
  PIN = { "path" => "runtime/sources.yml", "below" => "ruby:", "before" => "  version: ", "after" => "" }.freeze

  def test_reads_the_version_its_line_states_at_the_commit
    read = at("ruby:\n  version: 4.1.0-dev\n")

    assert_equal ["4.1.0-dev", nil, "runtime/sources.yml at 4f2a9c1"], [read.version.to_s, read.problem, read.to_s]
  end

  def test_says_the_file_is_missing
    assert_said "runtime/sources.yml at 4f2a9c1 is not a file; put the version-from setting right", at(nil)
  end

  def test_says_the_file_has_no_line_its_declaration_describes
    assert_said "runtime/sources.yml at 4f2a9c1 has no line its version-from declaration describes; put the " \
                "version-from setting right", at("ruby:\n  ref: master\n")
  end

  def test_says_the_line_states_no_version_of_semantic_versioning
    assert_said "runtime/sources.yml at 4f2a9c1 states 4.1, which is no version such as 4.1.0 or 4.1.0-dev",
                at("ruby:\n  version: 4.1\n")
  end

  def test_reads_a_kind_of_two_lines_when_both_state_one_version
    lock = { "path" => "Gemfile.lock", "kind" => "Gemfile.lock", "name" => "invoice" }

    assert_equal "0.3.2", at(Lockfiles::GEMFILE_LOCK, lock).version.to_s
  end

  def test_says_the_lines_of_a_kind_of_two_lines_state_two_versions
    lock = { "path" => "Gemfile.lock", "kind" => "Gemfile.lock", "name" => "invoice" }

    assert_said "Gemfile.lock at 4f2a9c1 states 0.3.2 and 0.4.0 on the lines its version-from declaration " \
                "describes", at(Lockfiles::GEMFILE_LOCK.sub("\n  invoice (0.3.2)\n", "\n  invoice (0.4.0)\n"), lock)
  end

  private

  def at(text, declaration = PIN)
    github = FakeGitHub.new(files: { [declaration.fetch("path"), SHA] => text }.compact)
    Cutter::DeclaredLine.new(declaration).at(github, SHA)
  end

  def assert_said(message, read)
    assert_equal message, read.problem
  end
end
