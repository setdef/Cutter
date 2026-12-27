# frozen_string_literal: true

require_relative "../recipes/unchecked"
require_relative "../scoop/bucket"
require_relative "../scoop/channel"
require_relative "kind"

module Cutter
  module RecipesAccount
    SCOOP = Kind.new(channel: Scoop::CHANNEL, place: "bucket", repository: "scoop-bucket",
                     shelf: ->(checkout, project) { Scoop::Bucket.new(checkout, Recipes::Unchecked, project) })
  end
end
