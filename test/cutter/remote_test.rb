# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/credentials"
require "cutter/remote"

class RemoteTest < Minitest::Test
  # Stands in for Git, and keeps what each command was given.
  class SpyGit
    Command = Data.define(:arguments, :config)

    attr_reader :commands

    def initialize = @commands = []

    def run(arguments, config: []) = @commands << Command.new(arguments, config)

    def try(arguments, config: [])
      run(arguments, config:)
      ["", true]
    end
  end

  def initialize(name)
    super
    @log = StringIO.new
    @git = SpyGit.new
    credentials = Cutter::Credentials.new("secret-token", "https://github.com")
    @remote = Cutter::Remote.new(url: "https://github.com/acme/invoice.git", branch: "trunk", credentials:, log: @log)
  end

  def test_says_before_it_fetches_what_it_fetches_from_where
    @remote.fetch(@git)

    assert_equal "Cutter: git fetch https://github.com/acme/invoice.git refs/heads/trunk\n", @log.string
  end

  def test_says_before_it_pushes_what_it_pushes_to_where
    @remote.push(@git)

    assert_equal "Cutter: git push https://github.com/acme/invoice.git HEAD:refs/heads/trunk\n", @log.string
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

  def limits = @git.commands.last.config.grep(/\Ahttp\./)
end
