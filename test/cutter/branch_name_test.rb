# frozen_string_literal: true

require "test_helper"
require "cutter/branch_name"
require "support/branch_names_documents"

class BranchNameTest < Minitest::Test
  DOCUMENTS = BranchNamesDocuments

  def self.taken_by_git?(name)
    system("git", "check-ref-format", "--branch", name, out: File::NULL, err: File::NULL)
  end

  def test_takes_each_name_that_git_takes_and_refuses_each_that_git_refuses
    names = DOCUMENTS::TAKEN_BY_GIT + DOCUMENTS::REFUSED_BY_GIT + DOCUMENTS::NEEDED

    assert_equal(names.select { self.class.taken_by_git?(it) }, names.grep(Cutter::BranchName::FORM))
  end

  def test_says_that_git_refuses_a_name
    assert_equal "is not a name that git takes for a branch", problems(["a..b"]).first
  end

  def test_says_what_cutter_needs_a_name_for
    assert_equal ["is a name that the build cop needs for the bisect/ branches it tries commits on",
                  "is a name that Cutter needs for the branches of release lines, such as release/1.0",
                  "is a name that a version's tag may have, such as v1.0.0, and GitHub could take one for the other"],
                 problems(%w[bisect release v1.0.0])
  end

  def test_finds_nothing_wrong_with_any_other_name
    assert_empty problems(DOCUMENTS::TAKEN_BY_GIT)
  end

  private

  def problems(names) = names.filter_map { Cutter::BranchName.new(it).problem }
end
