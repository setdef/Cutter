# frozen_string_literal: true

require "shellwords"

module Cutter
  module Npm
    module Connecting
      def self.command(names) = "cutter connect npm #{Shellwords.join(names)}"
    end
  end
end
