# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/credentials"
require "cutter/reached_branch"
require "cutter/remote"

class RemoteTest < Minitest::Test
  class SpyGit
    Command = Data.define(:arguments, :config)

    attr_reader :commands

    def initialize = @commands = []

    def run(arguments, config: []) = @commands << Command.new(arguments, config)

    def try(arguments, config: [])
      run(arguments, config:)
      ["", true, ""]
    end
  end

  # A line with no branch, read from its newest tag.
  Uncut = Data.define(:branch, :ref)

  CULPRIT = "a" * 40
  URL = "https://github.com/acme/invoice.git"

  def initialize(name)
    super
    @log = StringIO.new
    @git = SpyGit.new
    @credentials = Cutter::Credentials.new("secret-token", "https://github.com")
    @remote = Cutter::Remote.new(url: URL, reach: Cutter::ReachedBranch.new("trunk"), credentials: @credentials,
                                 log: @log)
  end

  def test_says_before_it_fetches_what_it_fetches_from_where
    @remote.fetch(@git)

    assert_equal "Cutter: git fetch https://github.com/acme/invoice.git refs/heads/trunk\n", @log.string
  end

  def test_fetches_each_commit_asked_for_beside_the_branch_at_the_depth_asked
    @remote.fetch(@git, CULPRIT, depth: 2)

    assert_equal ["fetch", "-q", "--depth=2", "--no-tags", "https://github.com/acme/invoice.git", "refs/heads/trunk",
                  CULPRIT], @git.commands.last.arguments
  end

  def test_says_before_it_fetches_each_commit_it_fetches
    @remote.fetch(@git, CULPRIT, depth: 2)

    assert_equal "Cutter: git fetch https://github.com/acme/invoice.git refs/heads/trunk #{CULPRIT}\n", @log.string
  end

  def test_says_before_it_pushes_what_it_pushes_to_where
    @remote.push(@git)

    assert_equal "Cutter: git push https://github.com/acme/invoice.git HEAD:refs/heads/trunk\n", @log.string
  end

  def test_leaves_out_what_the_ref_it_reads_holds
    tagged.fetch_lacking(@git, "refs/tags/v1.1.0")

    assert_includes @git.commands.last.arguments, "--shallow-exclude=refs/tags/v1.0.3"
  end

  def test_fetches_the_ref_it_reads
    tagged.fetch(@git)

    assert_includes @git.commands.last.arguments, "refs/tags/v1.0.3"
  end

  def test_pushes_to_the_branch_of_what_it_reaches_whatever_ref_it_reads
    tagged.push(@git)

    assert_includes @git.commands.last.arguments, "HEAD:refs/heads/release/1.0"
  end

  def test_gives_a_fetch_a_limit_for_a_transfer_that_stalls
    @remote.fetch(@git)

    assert_equal %w[http.lowSpeedLimit=1000 http.lowSpeedTime=60], limits
  end

  def test_gives_a_push_a_limit_for_a_transfer_that_stalls
    @remote.push(@git)

    assert_equal %w[http.lowSpeedLimit=1000 http.lowSpeedTime=60], limits
  end

  def test_keeps_the_token_out_of_what_it_says
    @remote.fetch(@git)
    @remote.push(@git)

    refute_includes @log.string, "secret-token"
  end

  private

  def tagged
    reach = Uncut.new("release/1.0", "refs/tags/v1.0.3")
    Cutter::Remote.new(url: URL, reach:, credentials: @credentials, log: @log)
  end

  def limits = @git.commands.last.config.grep(/\Ahttp\./)
end
