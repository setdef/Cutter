# frozen_string_literal: true

module Cutter
  module RubyGems
    class Refusal < StandardError
      def self.answered(request, answer, said = "")
        answered = "RubyGems.org answered #{answer.code} to #{request.method} #{request.path}"
        new(said.empty? ? answered : "#{answered}: #{said}")
      end
    end
  end
end
