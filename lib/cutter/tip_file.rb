# frozen_string_literal: true

require_relative "branch_file"

module Cutter
  class Unwritable < StandardError; end

  class TipFiles
    def initialize(checkout, files)
      @files = files.map { TipFile.new(it, BranchFile.new(checkout, it.path)) }
    end

    def versions
      problem = @files.lazy.filter_map(&:problem).first
      raise Unwritable, problem if problem

      @files.map(&:version)
    end

    def states?(version) = @files.all? { it.states?(version) }

    def write(version)
      # Each file is read again as it is written, since two declarations may
      # name one file.
      @files.each { it.write(version) }
    end
  end

  class TipFile
    def initialize(file, place)
      @file = file
      @place = place
    end

    def problem = ("#{@place} is not a file" unless @place.read)

    def version = @file.stated(@place.read.to_s)

    def states?(version) = @file.states?(@place.read.to_s, version)

    def write(version) = @place.rewrite { @file.written(it, version) }
  end
end
