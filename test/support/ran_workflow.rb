# frozen_string_literal: true

require "cutter/seen_run"

module RanWorkflow
  def self.by(event)
    Cutter::SeenRun.new(id: 7, event:, status: "queued", url: "https://github.com/run/7")
  end

  def self.on(fake, ran, **state)
    runs = { ran => [by("push")] }
    Class.new(fake) { define_method(:runs_of) { |workflow, _commit| runs.fetch(workflow, []) } }.new(**state)
  end
end
