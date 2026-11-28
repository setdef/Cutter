# frozen_string_literal: true

require_relative "changelog"
require_relative "recorded_changelog"

module Cutter
  class BranchChangelog
    # What #write returns when the changelog has a heading for the release.
    RECORDED = :recorded

    def initialize(checkout:, path:, record:, log:)
      @checkout = checkout
      @path = path
      @record = record
      @log = log
    end

    def write
      text = @checkout.read(@path)
      text ? write_text(text) : "#{changelog} is not a file"
    end

    private

    def write_text(text)
      # Writing the changelog back would turn each byte that isn't UTF-8 into
      # another, so the record leaves the file alone.
      return "#{changelog} is not UTF-8; save it as UTF-8" unless text.valid_encoding?
      return already_recorded if Changelog.new(text).released?(@record.version)

      write_record(RecordedChangelog.new(text, @record))
    end

    def already_recorded
      @log.puts "Cutter: #{changelog} has a ## [#{@record.version}] heading, " \
                "so #{@checkout.branch} already records #{@record.tag}"
      RECORDED
    end

    def write_record(recorded)
      problem = recorded.problem
      return "#{changelog} #{problem}" if problem

      @checkout.write(@path, recorded.to_s)
      nil
    end

    def changelog = "#{@path} at #{@checkout.tip[0, 7]} on #{@checkout.branch}"
  end
end
