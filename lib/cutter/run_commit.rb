# frozen_string_literal: true

require "json"

module Cutter
  class RunCommit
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
