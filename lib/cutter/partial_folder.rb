# frozen_string_literal: true

require_relative "folder"
require_relative "unpublishable"

module Cutter
  class PartialFolder < Folder
    def initialize(path, name)
      super(path)
      @name = name
    end

    def symlink = refuse

    def paths = refuse

    private

    def refuse = raise(Unpublishable, "the artifact #{@name} could not be downloaded from this run")
  end
end
