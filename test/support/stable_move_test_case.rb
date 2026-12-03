# frozen_string_literal: true

require "cutter/issues"
require "cutter/issues/tally"
require "stringio"
require "cutter/stable_move"
require "cutter/step"
require "support/stable_repository"

class StableMoveTestCase < Minitest::Test
  RELEASED = StableRepository::RELEASED
  TAGGED = StableRepository::TAGGED

  def initialize(name)
    super
    @out = StringIO.new
    @summary = nil
    @github = nil
  end

  private

  attr_reader :github, :summary

  def move(name = "v1.1.0", **held)
    @github = FakeGitHub.new(**StableRepository::HELD, **held)
    StepEnvironment.open do |env|
      status = Cutter::StableMove.new(StableRepository.stable(@github, name), @github, Cutter::Step.new(env, @out),
                                      Cutter::Issues::Tally.new(Cutter::Issues::NOBODY)).run
      @summary = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
      status
    end
  end

  def moved = github.moved

  def annotations = @out.string
end
