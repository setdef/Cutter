# frozen_string_literal: true

require_relative "branch_commit"
require_relative "branch_file"

module Cutter
  class Unwritable < StandardError; end

  class TipFiles
    def initialize(checkout, files)
      @files = files.map { TipFile.new(it, BranchFile.new(checkout, it.path)) }
    end

    def write(version)
      # Each file is read again as it is written, since two declarations may
      # name one file.
      barred = @files.lazy.filter_map { it.barred(version) }.first
      raise Unwritable, barred if barred

      @files.each { it.write(version) }
    end
  end

  class TipFile
    def initialize(file, place)
      @file = file
      @place = place
    end

    def barred(version)
      return if !BranchCommit::WORKFLOWS.match?(@file.path) || states?(version)

      "#{@place} is a workflow file, which the run's token can't change"
    end

    def states?(version) = @file.states?(@place.read.to_s, version)

    def write(version) = @place.rewrite { @file.written(it, version) }
  end
end
