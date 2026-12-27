# frozen_string_literal: true

module Cutter
  module RecipesAccount
    Kind = Data.define(:channel, :place, :repository, :shelf)

    class Kind
      # @dynamic channel, place, repository, shelf

      def to_s = channel.to_s

      def job = channel.job

      def workflow = "#{job}.yml"

      def key = "#{place}-key"

      def secret = "#{job}_#{place}_key".upcase
    end
  end
end
