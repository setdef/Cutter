# frozen_string_literal: true

require_relative "../recipes/channel"

module Cutter
  module Scoop
    CHANNEL = Recipes::Channel.new("Scoop", "scoop", "Scoop manifest")
  end
end
