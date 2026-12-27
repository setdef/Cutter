# frozen_string_literal: true

require_relative "blocked_version"
require_relative "cut_judge"
require_relative "cut_tagged"
require_relative "cut_tree"
require_relative "run_build"

module Cutter
  class CutBuild < RunBuild
    def initialize(env, github, commit)
      super(env, github)
      # @dynamic commit
      @commit = commit
      @cut = nil
    end

    def writes(_previews)
      # The cut commit states each version that the run releases.
      []
    end

    def placed(tagged)
      # A tag that an earlier try of the run made stays where it is.
      tagged.commit == ran && commit != ran ? CutTagged.new(tagged.tag, commit) : tagged
    end

    def candidate(preview, tagged, share)
      inputs = inputs(preview)
      tag = tagged.tag
      inputs.release(tagged, share, CutTree.new(cut, inputs.tree(tag), tag))
    end

    def problem(tagged, preview)
      # What kept the cut workflow from writing the version, which a person
      # may have to put right, says more than that it wrote none.
      tag = tagged.tag
      BlockedVersion.new(tag, preview.project.files_at(github, preview.news, tag)).problem(ran) || super
    end

    private

    # @dynamic commit
    attr_reader :commit

    def ran = env.fetch("GITHUB_SHA")

    def cut = @cut ||= CutJudge.new(github, ran, env.settings.packages).of(commit)
  end
end
