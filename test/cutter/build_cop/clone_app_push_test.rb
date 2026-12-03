# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"

class BuildCopCloneAppPushTest < CloneTestCase
  class Counted
    # Credentials that count how often git was given them.
    attr_reader :uses

    def initialize(token, server)
      @credentials = Cutter::Credentials.new(token, server)
      @uses = 0
    end

    def with(&)
      @uses += 1
      @credentials.with(&)
    end
  end

  def initialize(name)
    super
    server = trunk.server_url
    @run = Counted.new("t", server)
    @app = Counted.new("app", server)
  end

  def test_fetches_with_the_runs_token_and_pushes_with_the_apps
    clone = app_clone
    clone.revert(tip, MESSAGE)

    assert_equal [nil, 1, 1, "revert: feat: writes CSV"],
                 [clone.push_with(@app), @run.uses, @app.uses, trunk.log.first[/\A[^<]*/].strip]
  end

  def test_says_the_branch_moved_when_a_push_came_first
    clone = app_clone
    clone.revert(tip, MESSAGE)
    trunk.push({ "README.md" => "# Invoice, in CSV\n" }, "docs: say it reads CSV")

    pushed = clone.push_with(@app)

    assert_equal [Cutter::BuildCop::Later, "trunk moved while the build cop reverted a commit on it; its next run " \
                                           "decides again"], [pushed.class, pushed.to_s]
  end

  private

  def app_clone
    Cutter::BuildCop::Clones.new(root, url: trunk.url, log: StringIO.new, credentials: @run).of("trunk")
  end
end
