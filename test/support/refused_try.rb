# frozen_string_literal: true

require "cutter/github/error"

module RefusedTry
  private

  def forbid(request)
    # GitHub refuses the token the request, as it does a branch at a commit
    # with a workflow file that no branch's tip has.
    github.define_singleton_method(request) do |*|
      raise Cutter::GitHub::Rejected.answered("POST /repos/acme/invoice/git/refs", 403)
    end
  end

  def refuse(request)
    # GitHub refuses the request, or each for a branch that the block picks.
    allowed = github.method(request)
    github.define_singleton_method(request) do |*given|
      raise Cutter::GitHub::Rejected.new("GitHub answered 422", status: 422) if !block_given? || yield(given.last)

      allowed.call(*given)
    end
  end
end
