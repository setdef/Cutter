# frozen_string_literal: true

require "cutter/build_cop/started_run"

class FakeWatch
  Started = Data.define(:workflow, :ref)

  def self.run(id, branch = "trunk")
    Cutter::BuildCop::StartedRun.new(id:, branch:, url: "https://example.test/runs/#{id}")
  end

  def initialize(started = {}, ends: {})
    @started = started
    @ends = ends
    @asked = Hash.new { |asked, what| asked[what] = [] }
  end

  def looks = @asked[:looks]

  def starts = @asked[:starts]

  def sinces = @asked[:sinces]

  def problem = nil

  def started(workflow, since)
    sinces << since
    @started.fetch(workflow, [])
  end

  def ended?(run)
    looks << run
    looks.count(run) >= @ends.fetch(run, Float::INFINITY)
  end

  def start_workflow(workflow, ref)
    starts << Started.new(workflow, ref)
    nil
  end
end

class TokenlessWatch < FakeWatch
  def problem = "no token"
end
