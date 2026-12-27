# frozen_string_literal: true

require "stringio"
require "test_helper"
require "support/scratch_repository"
require "support/tagged_repository"
require "cutter/command_line/repository"

class MergedTagsTest < Minitest::Test
  SUBJECT = "chore: write v0.4.0 into the version files"

  def initialize(name)
    super
    @trace = StringIO.new
  end

  def test_counts_the_tag_of_a_version_commit_beside_the_branch
    assert_equal(%w[v0.3.2 v0.4.0], names { it.beside(SUBJECT, "v0.4.0") })
  end

  def test_counts_that_tag_after_later_commits
    assert_equal(%w[v0.3.2 v0.4.0], names { it.beside(SUBJECT, "v0.4.0").onward })
  end

  def test_leaves_out_the_tag_of_any_other_commit_beside_the_branch
    assert_equal(["v0.3.2"], names { it.beside("feat: read TSV", "v0.4.0") })
  end

  def test_leaves_out_the_tag_of_a_version_commit_on_a_commit_that_the_branch_lacks
    assert_equal(["v0.3.2"], names { it.beside("feat: read TSV", "other", SUBJECT, "v0.4.0") })
  end

  def test_leaves_out_the_tag_when_a_shallow_clone_lacks_the_parent
    assert_equal(["v0.3.2"], names { it.shallow(SUBJECT, "v0.4.0") })
  end

  def test_finds_no_tag_in_a_repository_with_no_commit
    ScratchRepository.open({ "VERSION" => "0.3.2\n" }) { |root| assert_empty tags(root) }
  end

  private

  def names
    TaggedRepository.open({ "VERSION" => "0.3.2\n" }, ["v0.3.2"]) do |root|
      yield TaggedRepository.new(root)
      tags(root)
    end
  end

  def tags(root) = Cutter::CommandLine::Repository.new(root, @trace, "lint").merged_tags.names
end
