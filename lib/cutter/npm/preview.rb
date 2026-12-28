# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "../unpublishable"
require_relative "../version_spelling"
require_relative "batch"
require_relative "connecting"
require_relative "standing"

module Cutter
  module Npm
    class Preview
      EMPTY = "This run released nothing, and its artifact holds no npm package that Cutter would publish."

      def initialize(registry, step)
        @registry = registry
        @step = step
      end

      def show(artifact)
        packages = artifact.packages("")
        @step.summarize(packages.empty? ? EMPTY : lines(Batch.new(packages)).join("\n"))
      rescue GitHub::Error, Unpublishable
        # Nobody asked for a release, so what stops the preview is no failure.
        @step.note("Cutter can't tell what it would publish to npm: #{$ERROR_INFO}")
      end

      private

      def standing(package) = Standing.new(package, @registry)

      def lines(batch)
        ordered = batch.ordered
        [*ordered.map { it.closed || line(it) }, *batch.lacking(@registry), *unknown(ordered)]
      end

      def line(package)
        return "npm has #{package} already." if standing(package).there?

        version = VersionSpelling::SEMVER.read(package.version)
        version ? would(package, version) : "Cutter wouldn't publish #{package}, a version it never releases."
      end

      def would(package, version)
        "Cutter would publish #{package} to npm, with the tag #{standing(package).dist_tag(version)}."
      end

      def unknown(packages)
        names = packages.reject { it.closed || standing(it).known? }.map(&:name)
        return [] if names.empty?

        ["npm doesn't have #{names.join(', ')} yet. Within the 2 days before the release, run " \
         "`#{Connecting.command(names)}`."]
      end
    end
  end
end
