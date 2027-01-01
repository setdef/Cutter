# frozen_string_literal: true

require_relative "../artifact_download"
require_relative "../recipes_step"
require_relative "../step"
require_relative "../told_releases"
require_relative "preview"

module Cutter
  module Recipes
    class Request
      def initialize(env, channel, out)
        @env = env
        @channel = channel
        @step = Step.new(env, out)
      end

      # @dynamic step
      attr_reader :step

      def told(remote) = ToldReleases.new(remote.desk(@step), @step, @channel)

      def releases = RecipesStep.new(@env.fetch("CUTTER_RELEASES"), @channel.job, @step)

      def preview(releases, place, published)
        artifact = @env.fetch("CUTTER_ARTIFACT")
        # A caller who asks for no preview gives no artifact.
        return unless releases.none? && !artifact.empty?

        Preview.new(place, @step).show(ArtifactDownload.new(@env).preview_folder, published)
      end
    end
  end
end
