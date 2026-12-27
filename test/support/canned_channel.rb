# frozen_string_literal: true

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

  attr_reader :log, :asked

  def initialize(outcomes)
    @outcomes = outcomes
    @log = []
    # What the channel says to do next, by whether every task succeeded.
    @nexts = { true => ["Release a version by Monday."], false => ["Run it again."] }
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

  def nexts(whole) = @nexts.fetch(whole)
end
