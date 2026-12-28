# frozen_string_literal: true

require "cutter/command_line/closing"

class CannedChannel
  # A task of the channel, whose `outcome` is nil, a problem, or an exception
  # it raises.
  Task = Struct.new(:package, :outcome, :log) do
    def todo = "trust the workflow"

    def done = "trusted now"

    def run
      log << package
      raise outcome if outcome.is_a?(Exception)

      outcome
    end
  end

  CLOSING = Cutter::CommandLine::Closing.new(["Release a version by Monday."], ["Run it again."])

  attr_reader :log, :asked

  def initialize(outcomes)
    @outcomes = outcomes
    @log = []
  end

  def plan(packages, project)
    @asked = [packages, project]
    self
  end

  def project = "acme/invoice"

  def tasks = @outcomes.map { |package, outcome| Task.new(package, outcome, @log) }

  def notes = ["You aren't logged in."]

  def open = @log << "open"

  def close = @log << "close"

  def closing = CLOSING
end
