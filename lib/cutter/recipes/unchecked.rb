# frozen_string_literal: true

module Cutter
  module Recipes
    module Unchecked
      def self.sound?(_recipe) = true

      def self.faults_apart(_recipe) = []

      def self.faults(_file) = []
    end
  end
end
