# frozen_string_literal: true

require_relative "../recipes/channel"

module Cutter
  module Homebrew
    CHANNEL = Recipes::Channel.new("Homebrew", "homebrew", "Homebrew formula")
  end
end
