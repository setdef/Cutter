# frozen_string_literal: true

require "json"

module Cutter
  class RunCommit
    def self.of_run(env) = new(env.fetch("GITHUB_SHA"))

    def self.of_tag(env)
      # A tag of another form than Cutter's has no version to tell of.
      name = env.fetch("GITHUB_REF_NAME")
      tag = env.settings.packages.of_tag(name).tag(name)
      new(env.fetch("GITHUB_SHA"), tag.version ? [tag] : [])
    end

    def initialize(commit, tags = [])
      @commit = commit
      @tags = tags
    end

    def tell(step)
      sole, *others = @tags.map(&:version)
      step.output(commit: @commit, version: others.empty? ? sole.to_s : "",
                  versions: JSON.generate(@tags.to_h { [it.prefix, it.version.to_s] }))
    end

    def keep(_path)
      # Only a commit of Cutter's needs a word to the release job.
      nil
    end

    def settle(_desk) = 0
  end
end
