# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/github/error"
require "cutter/stable_move"
require "support/stable_repository"

class StableMoveStopTest < Minitest::Test
  # GitHub's refusal of a token that can't move the branch.
  REFUSED = "GitHub answered 403 to PATCH /repos/acme/invoice/git/refs/heads/stable"

  class Refusing < FakeGitHub
    def branch(_name) = raise(Cutter::GitHub::Error, REFUSED)
  end

  def initialize(name)
    super
    @out = StringIO.new
  end

  def test_says_what_moves_stable_and_succeeds_when_github_refuses_the_move
    message = "#{REFUSED}; to move stable, run this release job again, or wait for the next release"

    assert_equal [0, "::warning::#{message}\n"], run_on(Refusing.new(**StableRepository::HELD))
  end

  private

  def run_on(github)
    StepEnvironment.open do |env|
      move = Cutter::StableMove.new(StableRepository.stable(github), github, StableRepository.report(env, @out))
      [move.run, @out.string]
    end
  end
end
