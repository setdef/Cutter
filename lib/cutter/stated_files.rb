# frozen_string_literal: true

require_relative "doubtful_places"
require_relative "stated_file"

module Cutter
  class StatedFiles
    def self.read(github, files, commit)
      # One request for each file, asked once.
      new(commit) { files.map { StatedFile.new(it, github.file(it.path, commit)) } }
    end

    def self.said(files) = files.map(&:to_s).uniq.join(", ")

    def initialize(commit, &reading)
      @commit = commit
      @reading = reading
      @stated = nil
    end

    def to_a = stated

    def files = stated.filter_map(&:file)

    def other_than(version) = stated.reject { it.states?(version) }

    def versions = stated.map(&:version)

    def ahead_of(version) = stated.select { it.ahead_of?(version) }

    def doubtful = DoubtfulPlaces::NONE

    def unread = (unread_versions.join(" or ") unless unread_versions.empty?)

    def to_s = "the version files at #{@commit[0, 7]}"

    private

    def stated = @stated ||= @reading.call

    def unread_versions = stated.select(&:unreadable?).map(&:version).uniq
  end
end
