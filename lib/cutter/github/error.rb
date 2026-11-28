# frozen_string_literal: true

module Cutter
  module GitHub
    class Error < StandardError; end

    class Unanswered < Error; end
  end
end
