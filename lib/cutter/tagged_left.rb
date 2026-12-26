# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "past_owners"
require_relative "version"
require_relative "written_files"

module Cutter
  class TaggedLeft
    def initialize(github, project, candidate)
      @tag = candidate.tagged.tag
      @news = candidate.news
      @target = Version.parse(@tag.version.to_s)
      @files = WrittenFiles.new(github, project, @news, @target)
    end

    def tell(step, checkouts)
      left = @files.left_by_cutter(PastOwners.new(checkouts.call("trunk"), @news, @target))
      step.summarize(said(left)) if left.any?
    rescue GitHub::Error, GitFailure
      # What this says changes nothing of the release.
      step.summarize("Cutter can't tell whether the tagged tree still states a version that it wrote: #{$ERROR_INFO}")
    end

    private

    def said(left)
      "The tree of #{@tag} still states a version that Cutter wrote before: #{left.join(', ')}. Write the version " \
        "you mean there."
    end
  end
end
