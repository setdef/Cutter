# frozen_string_literal: true

require_relative "../homebrew/channel"
require_relative "../homebrew/tap"
require_relative "kind"

module Cutter
  module RecipesAccount
    HOMEBREW = Kind.of(Homebrew::CHANNEL, %w[tap homebrew-tap], Homebrew::Tap)
  end
end
