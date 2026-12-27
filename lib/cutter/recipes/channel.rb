# frozen_string_literal: true

require_relative "../issues/concern"
require_relative "../unread_releases"

module Cutter
  module Recipes
    class Channel
      DOCS = "https://github.com/setdef/Cutter/blob/trunk/docs/reference"

      # @dynamic job
      attr_reader :job

      def initialize(name, job, recipe)
        @name = name
        @job = job
        @recipe = recipe
      end

      def to_s = @name

      def unread = UnreadReleases.new(job, @name, page)

      def failure(release) = "Cutter can't publish #{release} to #{@name}"

      def concern(release, problems)
        Issues::Concern.new(
          key: release.key, title: "Cutter can't publish `#{release}` to #{@name}", happened: problems,
          tried: "Cutter tried to put the release #{release} in the project's #{@recipe}, as [the #{@name} " \
                 "workflow](#{page}) says. The one that was there still installs the version before.",
          todo: "Put right what the lines under What happened say, then run the `#{job}` job of the run named below " \
                "again. For a deploy key that is missing or gone, run `cutter connect #{job}` first. A later release " \
                "does without this one: once your #{@recipe}s are past this release, Cutter closes this issue."
        )
      end

      private

      def page = "#{DOCS}/#{job}.md"
    end
  end
end
