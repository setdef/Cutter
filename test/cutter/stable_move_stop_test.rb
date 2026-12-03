# frozen_string_literal: true

require "test_helper"
require "cutter/issues"
require "cutter/issues/tally"
require "stringio"
require "cutter/github/error"
require "cutter/stable_move"
require "cutter/step"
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

  def test_warns_that_a_later_run_moves_stable_and_succeeds_when_github_refuses_the_move
    message = "#{REFUSED}; a later run of the release job moves stable"

    assert_equal [0, "::warning::#{message}\n"], run_on(Refusing.new(**StableRepository::HELD))
  end

  private

  def run_on(github)
    StepEnvironment.open do |env|
      [Cutter::StableMove.new(StableRepository.stable(github), github, Cutter::Step.new(env, @out),
                              Cutter::Issues::Tally.new(Cutter::Issues::NOBODY)).run, @out.string]
    end
  end
end
