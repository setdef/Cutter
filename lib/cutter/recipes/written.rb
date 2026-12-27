# frozen_string_literal: true

module Cutter
  module Recipes
    module Written
      def name = File.basename(path, ".*")

      def put_in(checkout) = checkout.put(path, text)
    end
  end
end
