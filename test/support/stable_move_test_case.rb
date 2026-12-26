# frozen_string_literal: true

require "stringio"
require "cutter/stable_move"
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
      status = moving(name, StableRepository.report(env, @out)).run
      @summary = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
      status
    end
  end

  def moving(name, report) = Cutter::StableMove.new(StableRepository.stable(github, name), github, report)

  def moved = github.moved

  def annotations = @out.string
end
