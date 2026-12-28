# frozen_string_literal: true

require_relative "branch_file"
require_relative "changelog"
require_relative "recorded_changelog"

module Cutter
  class BranchChangelog
    # What #write returns when the changelog has a heading for the release.
    RECORDED = :recorded

    def initialize(checkout:, path:, record:, log:)
      @file = BranchFile.new(checkout, path)
      @record = record
      @log = log
    end

    def source = "the changelog"

    def write
      text = @file.read
      text ? write_text(text) : "#{@file} is not a file"
    end

    def problem
      # RECORDED, the one Symbol, says that the heading is there already.
      wrote = write
      wrote unless wrote.is_a?(Symbol)
    end

    private

    def write_text(text)
      # Writing the changelog back would turn each byte that isn't UTF-8 into
      # another, so the record leaves the file alone.
      return "#{@file} is not UTF-8; save it as UTF-8" unless text.valid_encoding?
      return already_recorded if Changelog.new(text).released?(@record.version)

      write_record(RecordedChangelog.new(text, @record, @file.commit))
    end

    def already_recorded
      @log.puts "Cutter: #{@file} has a ## [#{@record.version}] heading, " \
                "so #{@file.branch} already records #{@record.tag}"
      RECORDED
    end

    def write_record(recorded)
      problem = recorded.problem
      return "#{@file} #{problem}" if problem

      @file.write(recorded.to_s)
      nil
    end
  end
end
