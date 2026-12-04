# frozen_string_literal: true

require_relative "fix"
require_relative "version"

module Cutter
  class ReleaseLine
    def self.of(tagged, prefix)
      version = tagged.version || Version::FIRST
      new("#{prefix}#{version.line_name}", tagged.commit, version.line) if version.stable?
    end

    def initialize(branch, tip, version, kinds = Fix::KINDS.values)
      @branch = branch
      @tip = tip
      @version = version
      @kinds = kinds
    end

    # @dynamic branch, tip
    attr_reader :branch, :tip

    def short = @tip[0, 7].to_s

    def ref = "refs/heads/#{@branch}"

    def head = @branch

    def carried(fixes, tip) = "Carried #{fixes} onto #{self} in #{tip}"

    def below?(released) = @version.stable? && @version < released.line

    # A fix of both kinds goes to a line that lives for either.
    def takes?(fix) = fix.kinds.intersect?(@kinds)

    def to_s = @branch
  end
end
