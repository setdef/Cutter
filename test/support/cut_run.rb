# frozen_string_literal: true

require "json"

# What a run of the cut step left: its exit status, the last value of each
# output, as GitHub takes it, its summary, and the tags and the commit in its
# record, or nil for no record.
CutRun = Data.define(:status, :outputs, :summary, :recorded)

class CutRun
  def self.read(status, env)
    outputs, summary = env.values_at("GITHUB_OUTPUT", "GITHUB_STEP_SUMMARY").map { File.read(it) }
    new(status, outputs.lines(chomp: true).to_h { it.split("=", 2) }, summary, kept(env.fetch("CUTTER_VERSION_RECORD")))
  end

  def self.kept(path) = (JSON.parse(File.read(path)).slice("tags", "cut") if File.exist?(path))

  def commit = outputs.fetch("commit")
end
