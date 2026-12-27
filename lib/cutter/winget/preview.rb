# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "release"
require_relative "unready"

module Cutter
  module WinGet
    class Preview
      NONE = "Cutter would propose nothing to WinGet: .config/cutter.yml gives no package there, or GitHub has no " \
             "release of one yet."

      def initialize(releases, source, step)
        @releases = releases
        @source = source
        @step = step
      end

      def show(proposals)
        shown = drafted(proposals)
        said(shown.empty? ? NONE : shown.join("\n\n"))
      rescue GitHub::Error, Unready
        said("Cutter can't tell what it would propose to WinGet: #{$ERROR_INFO}")
      end

      private

      def said(text)
        @step.summarize(text)
        # Nobody asked for a release, so what stops the preview is no failure.
        0
      end

      def drafted(proposals)
        proposals.all.filter_map { |prefix, proposal| candidate(prefix)&.then { proposal.show(it) } }
      end

      def candidate(prefix) = @releases.newest(prefix)&.then { @source.candidate(it.tag, it.version) }
    end
  end
end
