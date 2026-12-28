# frozen_string_literal: true

require "support/patch_scenario"

# What a bare repository holds on the branches a patch's record goes to.
RecordedBranches = Data.define(:server, :scenario) do
  def changelogs = file(scenario.changelog)

  def versions = file("VERSION")

  def latest = scenario.branches.to_h { [it, server.log(it).first] }

  private

  def file(path) = scenario.branches.to_h { [it, server.file(path, it)] }
end
