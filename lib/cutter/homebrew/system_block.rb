# frozen_string_literal: true

module Cutter
  module Homebrew
    class SystemBlock
      # Homebrew's names for a processor, where a formula is for it alone.
      ALONE = { "arm" => "arm64", "intel" => "x86_64" }.freeze

      def initialize(system, processors, sources)
        @system = system
        @processors = processors
        @sources = sources
      end

      def to_s
        parts = [*alone, *blocks]
        parts.empty? ? "" : "  on_#{@system} do\n#{parts.join("\n\n")}\n  end"
      end

      private

      def alone
        ["    depends_on arch: :#{ALONE.fetch(@processors.fetch(0))}"] if @processors.one?
      end

      def blocks
        @sources.map { |processor, lines| "    on_#{processor} do\n#{lines.map { "      #{it}\n" }.join}    end" }
      end
    end
  end
end
