# frozen_string_literal: true

module Cutter
  class Publication
    def initialize(recorded, artifact, tree)
      @recorded = recorded
      @artifact = artifact
      @tree = tree
    end

    def problem = (@tree.problem || @artifact.problem unless published?)

    def published? = @recorded.published?

    def finished? = published? && @recorded.finished?

    def done = @recorded.done

    def unfinished = @recorded.unfinished

    def assets = @artifact.assets
  end
end
