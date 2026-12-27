# frozen_string_literal: true

require_relative "../recipes/standing"
require_relative "../recipes/written"
require_relative "../unpublishable"
require_relative "edits"
require_relative "stanzas"

module Cutter
  module Homebrew
    class Formula
      include Recipes::Written

      BOTTLED = "has a bottle block, whose files are of the version before; Cutter updates only a formula that " \
                "installs the release's files"

      def initialize(path, text)
        @path = path
        @text = text
        @stanzas = Stanzas.of(text)
      end

      # @dynamic path, text
      attr_reader :path, :text

      def standing(release)
        # A formula such as invoice@1.2 stays at the versions its name gives.
        Recipes::Standing.new(@stanzas.sources_of(release).map(&:version), name.partition("@").last)
      end

      def at(release)
        raise Unpublishable, "#{path} #{BOTTLED}" if @stanzas.bottled?

        Formula.new(path, Edits.new(@stanzas, release).in(text))
      end
    end
  end
end
