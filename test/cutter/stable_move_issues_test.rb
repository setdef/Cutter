# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/github/error"
require "cutter/issues/tally"
require "cutter/stable_move"
require "cutter/step"
require "support/stable_repository"

class StableMoveIssuesTest < Minitest::Test
  class KeptDesk
    # The titles of the concerns, and the keys found gone, that the move
    # hands it.
    attr_reader :kept

    def settle(concerns, cleared, status)
      @kept = [concerns.map(&:title), cleared]
      status
    end
  end

  class Answering < FakeGitHub
    def initialize(error)
      # GitHub answers the move with `error`.
      super(**StableRepository::HELD)
      @error = error
    end

    def branch(_name) = raise(@error)
  end

  STAYS = ["Cutter can't move `stable`"].freeze

  def self.move(github, tally)
    StepEnvironment.open do |env|
      report = Cutter::StableReport.new(Cutter::Step.new(env, StringIO.new), tally, "stable")
      Cutter::StableMove.new(StableRepository.stable(github), github, report).run
    end
  end

  def initialize(name)
    super
    @desk = KeptDesk.new
  end

  def test_leaves_stable_for_a_person_when_github_refuses_the_move_with_a_4xx
    assert_equal [STAYS, []], kept(Answering.new(Cutter::GitHub::Error.new("GitHub answered 403", status: 403)))
  end

  def test_leaves_nothing_for_a_person_when_github_fails_with_a_5xx_or_a_rate_limit_refuses_the_move
    errors = [Cutter::GitHub::Error.new("GitHub answered 502", status: 502),
              Cutter::GitHub::Limited.new("GitHub answered 403", status: 403)]

    assert_equal([[[], []]] * 2, errors.map { |error| kept(Answering.new(error)) })
  end

  def test_says_stable_is_where_it_belongs_once_it_moves_it
    assert_equal [[], ["release stable"]], kept(FakeGitHub.new(**StableRepository::HELD))
  end

  def test_tells_a_person_what_moves_stable_once_the_cause_is_gone
    assert_includes Cutter::StableConcerns.behind("stable", "GitHub answered 403").body("[Run 7]"),
                    "run the `release` job of the run named below again, or let your next release move `stable`."
  end

  private

  def kept(github)
    tally = Cutter::Issues::Tally.new(@desk)
    self.class.move(github, tally)
    tally.settle(0)
    @desk.kept
  end
end
