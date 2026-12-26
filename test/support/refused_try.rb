# frozen_string_literal: true

require "cutter/github/error"

module RefusedTry
  private

  def refuse(request)
    # GitHub refuses the request, or each for a branch that the block picks.
    allowed = github.method(request)
    github.define_singleton_method(request) do |*given|
      raise Cutter::GitHub::Rejected.new("GitHub answered 422", status: 422) if !block_given? || yield(given.last)

      allowed.call(*given)
    end
  end
end
