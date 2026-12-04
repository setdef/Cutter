# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/credentials"
require "cutter/remote"
require "support/spy_git"

class RemoteReachTest < Minitest::Test
  # A line with no branch, read from its newest tag.
  Uncut = Data.define(:branch, :ref)

  def initialize(name)
    super
    @git = SpyGit.new
    @remote = Cutter::Remote.new(url: "https://github.com/acme/invoice.git",
                                 reach: Uncut.new("release/1.0", "refs/tags/v1.0.3"),
                                 credentials: Cutter::Credentials.new("t", "https://github.com"), log: StringIO.new)
  end

  def test_leaves_out_what_the_ref_it_reads_holds
    @remote.fetch_lacking(@git, "refs/tags/v1.1.0")

    assert_includes arguments, "--shallow-exclude=refs/tags/v1.0.3"
  end

  def test_fetches_the_ref_it_reads
    @remote.fetch(@git)

    assert_includes arguments, "refs/tags/v1.0.3"
  end

  def test_pushes_to_the_branch_it_reaches_whatever_ref_it_reads
    @remote.push(@git)

    assert_includes arguments, "HEAD:refs/heads/release/1.0"
  end

  private

  def arguments = @git.commands.last.arguments
end
