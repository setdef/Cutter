# frozen_string_literal: true

require_relative "../recipes/unchecked"

module Cutter
  module RecipesAccount
    Kind = Data.define(:channel, :place, :repository, :shelf)

    class Kind
      # @dynamic channel, place, repository, shelf

      def self.of(channel, names, shelf)
        new(channel:, place: names.fetch(0), repository: names.fetch(1),
            shelf: ->(checkout, project) { shelf.new(checkout, Recipes::Unchecked, project) })
      end

      def to_s = channel.to_s

      def job = channel.job

      def workflow = "#{job}.yml"

      def key = "#{place}-key"

      def secret = "#{job}_#{place}_key".upcase
    end
  end
end
