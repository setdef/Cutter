# frozen_string_literal: true

require "cutter/anonymous"
require "cutter/scoop/buckets"
require "cutter/scoop/channel"
require "support/fake_validator"
require "support/invoice_manifest"
require "support/recipe_server"
require "support/recipe_test_case"
require "support/recipes_run"

class BucketTestCase < RecipeTestCase
  CHANNEL = Cutter::Scoop::CHANNEL
  THERE = { InvoiceManifest::PATH => InvoiceManifest::TEXT }.freeze
  FILES = { "invoice-x64-mingw-ucrt.zip" => "x64", "invoice-1.3.0-arm64.zip" => "arm" }.freeze

  # What a test's release and bucket are, unless it says otherwise.
  USUAL = { tag: "v1.3.0", files: FILES, faults: ->(_text) { [] } }.freeze

  def self.place(server, given)
    folder = File.join(File.dirname(server.url), "checkouts")
    buckets = Cutter::Scoop::Buckets.new(server, FakeValidator.new(&given.fetch(:faults)), folder)
    Cutter::Recipes::Place.new(Cutter::Scoop::CHANNEL, RecipesRun::REPOSITORY, buckets, Cutter::Anonymous)
  end
end
