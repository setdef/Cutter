# frozen_string_literal: true

require_relative "folder"
require_relative "unpublishable"

module Cutter
  class PartialFolder < Folder
    def initialize(path, problem)
      super(path)
      @problem = problem
    end

    def symlink = refuse

    def paths = refuse

    private

    def refuse = raise(Unpublishable, @problem)
  end
end
