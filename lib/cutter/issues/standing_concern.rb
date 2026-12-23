# frozen_string_literal: true

require_relative "concern"

module Cutter
  module Issues
    class StandingConcern < Concern
      LASTS = "Cutter updates this issue while the problem lasts, and never closes it."

      private

      def lasts = LASTS
    end
  end
end
