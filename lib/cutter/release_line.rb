# frozen_string_literal: true

require_relative "fix"
require_relative "version"

module Cutter
  class ReleaseLine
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

    def verdict(lines, workflow) = lines.tested(workflow, @branch, @tip)

    def carried(fixes, tip) = "Carried #{fixes} onto #{self} in #{tip}"

    def below?(released) = @version.stable? && @version < released.line

    def taken(fixes) = fixes.select { it.kinds.intersect?(@kinds) }

    def taking(kinds) = ReleaseLine.new(@branch, @tip, @version, kinds)

    def to_s = @branch
  end
end
