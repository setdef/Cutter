# frozen_string_literal: true

require_relative "../recipes/first_recipes"
require_relative "../recipes/program_archives"
require_relative "first_manifest"
require_relative "layout"
require_relative "manifest"

module Cutter
  module Scoop
    class Bucket
      def initialize(checkout, validator, project)
        @checkout = checkout
        @project = project
        @validator = validator
      end

      # @dynamic checkout
      attr_reader :checkout

      def recipes = layout.paths.filter_map { |path| checkout.read(path)&.then { Manifest.new(path, it) } }

      def first(release)
        manifests = FirstManifest.all(@project, release).map { it.manifest(layout.home) }
        versioned = Recipes::ProgramArchives.new(release, FirstManifest::FORM).versioned
        Recipes::FirstRecipes.new(manifests, versioned, "manifest")
      end

      def following(found, release)
        # A manifest that is behind the project's others stays there, as a
        # copy that someone keeps for an older version does.
        versions = found.to_h { [it, it.standing(release).version] }
        highest = versions.values.compact.max
        versions.select { |_, version| version == highest }.keys
      end

      def sound?(manifest) = faults(manifest).empty?

      def faults(manifest) = @validator.faults(File.join(checkout.folder, manifest.path))

      private

      def layout = Layout.new(checkout.folder)
    end
  end
end
