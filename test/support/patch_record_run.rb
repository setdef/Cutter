# frozen_string_literal: true

require "support/patch_recorder"
require "support/patch_scenario"

PatchRecordRun = Data.define(:status, :requests, :changelogs, :versions, :logs)

class PatchRecordRun
  def self.run(scenario = PatchScenario::PROJECT) = runs[scenario]

  def self.runs = @runs ||= Hash.new { |runs, scenario| runs[scenario] = PatchRecorder.new(scenario).perform }

  def dispatched = requests.select { it.verb == "POST" }.map { it.json.fetch("ref") }
end
