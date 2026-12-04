# frozen_string_literal: true

require_relative "version"

module Cutter
  class ReleaseLine
    def self.of(tagged, prefix)
      version = tagged.version || Version::FIRST
      new("#{prefix}#{version.line_name}", tagged.commit, version.line) if version.stable?
    end

    def initialize(branch, tip, version)
      @branch = branch
      @tip = tip
      @version = version
    end

    # @dynamic branch, tip
    attr_reader :branch, :tip

    def short = @tip[0, 7].to_s

    def ref = "refs/heads/#{@branch}"

    def below?(released) = @version.stable? && @version < released.line

    def to_s = @branch
  end
end
