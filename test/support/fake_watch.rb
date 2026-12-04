# frozen_string_literal: true

require "cutter/build_cop/started_run"

class FakeWatch
  Started = Data.define(:workflow, :ref)

  def self.run(id, branch = "trunk")
    Cutter::BuildCop::StartedRun.new(id:, branch:, url: "https://example.test/runs/#{id}")
  end

  def initialize(started = {}, ends: {}, settings: nil)
    @started = started
    @ends = ends
    # What the settings file holds, or the error that reading it raises.
    @settings = settings
    @asked = Hash.new { |asked, what| asked[what] = [] }
  end

  def looks = @asked[:looks]

  def read = @asked[:read]

  def starts = @asked[:starts]

  def sinces = @asked[:sinces]

  def problem = nil

  def file(path, commit)
    read << [path, commit]
    raise @settings if @settings.is_a?(Exception)

    @settings
  end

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
