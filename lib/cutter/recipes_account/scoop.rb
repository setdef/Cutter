# frozen_string_literal: true

require_relative "../scoop/bucket"
require_relative "../scoop/channel"
require_relative "kind"

module Cutter
  module RecipesAccount
    SCOOP = Kind.of(Scoop::CHANNEL, %w[bucket scoop-bucket], Scoop::Bucket)
  end
end
