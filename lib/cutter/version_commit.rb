# frozen_string_literal: true

require_relative "holds"

module Cutter
  class VersionCommit
    def initialize(writes, check, push)
      @writes = writes
      @check = check
      @push = push
    end

    def release(_step, _err)
      # Nothing is fetched or pushed for a version that something holds back,
      # and it holds back no other.
      held = @writes.to_h { [it, @check.hold(it)] }.compact
      left = @writes - held.keys
      Holds.new([*held.values, *(@push.hold(left).parts if left.any?)])
    end
  end
end
