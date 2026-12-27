# frozen_string_literal: true

require_relative "../unpublishable"

module Cutter
  module RubyGems
    class Refusal < Unpublishable
      def self.answered(asked, code, said)
        answered = "RubyGems.org answered #{code} to #{asked}"
        new(said.empty? ? answered : "#{answered}: #{said}")
      end
    end
  end
end
