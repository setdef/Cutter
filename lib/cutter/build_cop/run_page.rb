# frozen_string_literal: true

module Cutter
  module BuildCop
    class RunPage
      # @dynamic id, url
      attr_reader :id, :url

      def initialize(id, url)
        @id = id
        @url = url
      end

      def link(label) = "#{label} [#{@id}](#{@url})"
    end
  end
end
