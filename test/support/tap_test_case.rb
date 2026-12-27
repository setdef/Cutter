# frozen_string_literal: true

require "cutter/anonymous"
require "cutter/homebrew/channel"
require "cutter/homebrew/taps"
require "support/fake_brew"
require "support/invoice_formula"
require "support/recipe_server"
require "support/recipes_run"

class TapTestCase < Minitest::Test
  THERE = { InvoiceFormula::PATH => InvoiceFormula::TEXT }.freeze
  FILES = { "invoice-arm64-darwin.tar.gz" => "mac", "invoice-x86_64-linux.tar.gz" => "linux" }.freeze
  # What a test's release and tap are, unless it says otherwise.
  USUAL = { tag: "v1.3.0", files: FILES, faults: ->(_text) { [] }, key: Cutter::Anonymous }.freeze

  def self.publish(server, given)
    tag, files, faults, key = USUAL.merge(given).values_at(:tag, :files, :faults, :key)
    folder = File.join(File.dirname(server.url), "checkouts")
    taps = Cutter::Homebrew::Taps.new(server, FakeBrew.new(folder, &faults), folder)
    channel = Cutter::Homebrew::CHANNEL
    RecipesRun.of(channel, Cutter::Recipes::Place.new(channel, RecipesRun::REPOSITORY, taps, key), { tag => files })
  end

  private

  attr_reader :ran

  def publish(server, **given)
    @ran = TapTestCase.publish(server, given)
  end
end
