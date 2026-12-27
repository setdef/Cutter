# frozen_string_literal: true

require_relative "place"

module Cutter
  module WinGet
    class Taken
      def initialize(community, account, identifier)
        @community = community
        @account = account
        @identifier = identifier
      end

      def past?(version) = merged.include?(version) || all.any? { Place.new(version, it).superseded? }

      def newest(version) = [*all, version].max

      private

      def merged = @merged ||= @community.catalog.versions(@identifier)

      def all = @all ||= [*merged, open&.version].compact

      def open = @community.request("#{@account}:#{@identifier.branch}")
    end
  end
end
