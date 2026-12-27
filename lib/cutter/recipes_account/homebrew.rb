# frozen_string_literal: true

require_relative "../homebrew/channel"
require_relative "../homebrew/tap"
require_relative "../recipes/unchecked"
require_relative "kind"

module Cutter
  module RecipesAccount
    HOMEBREW = Kind.new(channel: Homebrew::CHANNEL, place: "tap", repository: "homebrew-tap",
                        shelf: ->(checkout, project) { Homebrew::Tap.new(checkout, Recipes::Unchecked, project) })
  end
end
