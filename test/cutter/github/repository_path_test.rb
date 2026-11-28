# frozen_string_literal: true

require "test_helper"
require "cutter/github/repository_path"

class GitHubRepositoryPathTest < Minitest::Test
  def test_encodes_each_part_and_keeps_the_slashes
    assert_equal "my%20docs/CHANGELOG%231.md", Cutter::GitHub::RepositoryPath.new("my docs/CHANGELOG#1.md").to_s
  end

  def test_refuses_a_path_that_leaves_the_repositorys_contents
    error = assert_raises(Cutter::GitHub::Error) { Cutter::GitHub::RepositoryPath.new("../../actions/secrets") }

    assert_equal "../../actions/secrets is no path of a file in the repository", error.message
  end

  def test_refuses_an_empty_part
    assert_raises(Cutter::GitHub::Error) { Cutter::GitHub::RepositoryPath.new("/CHANGELOG.md") }
  end

  def test_refuses_a_dot
    assert_raises(Cutter::GitHub::Error) { Cutter::GitHub::RepositoryPath.new("./CHANGELOG.md") }
  end
end
