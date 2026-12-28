# frozen_string_literal: true

require "support/homebrew_run"
require "support/invoice_manifest"
require "support/scoop_trunk"

class ScoopRun < HomebrewRun
  EXE = File.expand_path("../../exe/scoop", __dir__)

  def self.recipes = InvoiceManifest

  def self.repository = "acme/scoop-bucket"

  def self.trunk = ScoopTrunk

  def self.exe = EXE

  def self.ended_of(input, variables) = SummarizedRun.of(exe, input, variables)
end
