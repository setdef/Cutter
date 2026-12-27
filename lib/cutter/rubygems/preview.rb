# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "built_gem"
require_relative "refusal"

module Cutter
  module RubyGems
    class Preview
      def initialize(catalog, step)
        @catalog = catalog
        @step = step
      end

      def show(folder)
        @step.summarize(lines(folder).join("\n"))
      rescue GitHub::Error, Refusal
        # Nobody asked for a release, so what stops the preview is no failure.
        @step.note("Cutter can't tell what it would publish to RubyGems.org: #{$ERROR_INFO}")
      end

      private

      def lines(folder)
        BuiltGem.all(folder).group_by(&:name).flat_map { |name, gems| said(name, gems) }
      end

      def said(name, gems)
        held = @catalog.files(name)
        gems.map { it.line(held.to_a) } + (held ? [] : [unknown(name)])
      end

      def unknown(name)
        "RubyGems.org doesn't have #{name} yet. Once GitHub has a release with it, run " \
          "`cutter connect rubygems #{name}`, which publishes it."
      end
    end
  end
end
