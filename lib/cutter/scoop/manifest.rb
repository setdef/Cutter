# frozen_string_literal: true

require_relative "../recipes/edit"
require_relative "../recipes/standing"
require_relative "../recipes/written"
require_relative "content"
require_relative "json_reading"

module Cutter
  module Scoop
    class Manifest
      include Recipes::Written

      def initialize(path, text)
        @path = path
        @text = text
        # Nothing where the file is no JSON, which Scoop can't install from.
        @content = Content.new(JsonReading.of(text))
      end

      # @dynamic path, text
      attr_reader :path, :text

      def standing(release)
        found = @content.sources_of(release).map(&:version)
        Recipes::Standing.new(found.empty? ? [] : found + @content.stated)
      end

      def at(release) = Manifest.new(path, Recipes::Edit.all(text, @content.edits(release)))
    end
  end
end
