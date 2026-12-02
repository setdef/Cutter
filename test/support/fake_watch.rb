# frozen_string_literal: true

require "cutter/build_cop/started_run"

class FakeWatch
  Started = Data.define(:workflow, :ref)

  # @dynamic looks, starts
  attr_reader :looks, :starts

  def self.run(id, branch = "trunk")
    Cutter::BuildCop::StartedRun.new(id:, branch:, url: "https://example.test/runs/#{id}")
  end

  def initialize(started = {}, ends: {})
    @started = started
    @ends = ends
    @looks = []
    @starts = []
  end

  def problem = nil

  def started(workflow, _since) = @started.fetch(workflow, [])

  def ended?(run)
    @looks << run
    @looks.count(run) >= @ends.fetch(run, Float::INFINITY)
  end

  def start_workflow(workflow, ref)
    @starts << Started.new(workflow, ref)
    nil
  end
end

class TokenlessWatch < FakeWatch
  def problem = "no token"
end
