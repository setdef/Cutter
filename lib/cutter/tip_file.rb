# frozen_string_literal: true

require_relative "branch_commit"
require_relative "branch_file"

module Cutter
  class Unwritable < StandardError; end

  class TipFiles
    def initialize(checkout, files)
      @files = files.map { TipFile.new(it, BranchFile.new(checkout, it.path)) }
    end

    def versions
      stop(@files.lazy.filter_map(&:problem).first)
      @files.map(&:version)
    end

    def states?(version) = @files.all? { it.states?(version) }

    def write(version)
      # Each file is read again as it is written, since two declarations may
      # name one file.
      stop(@files.lazy.filter_map { it.barred(version) }.first)
      @files.each { it.write(version) }
    end

    private

    def stop(problem) = (raise Unwritable, problem if problem)
  end

  class TipFile
    def initialize(file, place)
      @file = file
      @place = place
    end

    def problem = ("#{@place} is not a file" unless @place.read)

    def barred(version)
      return if !BranchCommit::WORKFLOWS.match?(@file.path) || states?(version)

      "#{@place} is a workflow file, which the run's token can't change"
    end

    def version = @file.stated(@place.read.to_s)

    def states?(version) = @file.states?(@place.read.to_s, version)

    def write(version) = @place.rewrite { @file.written(it, version) }
  end
end
