# frozen_string_literal: true

require "cutter/push_answer"

class FakeLineClones
  class Clone
    def initialize(fixes, push)
      # The line's clone lists the fixes a test gives it, carries each unless
      # the test gives a problem for it, and pushes as a test says: `:pushed`
      # or `:raced`.
      @fixes = fixes
      @push = push
      @log = []
      @tip = "c" * 40
    end

    attr_reader :tip

    def carried = @log.grep(String)

    def pushes = @log.grep(Symbol)

    def fixes(_released) = @fixes.keys

    def carry(fix) = @fixes.fetch(fix).tap { @log << fix.sha unless it }

    def push = answer(:run)

    def push_with(credentials) = answer(credentials)

    def workflows_changed?(since)
      # No fix a test carries changes a workflow file since the line's tip.
      since == @tip
    end

    private

    def answer(token)
      @log << token
      out = @push == :raced ? "!\tHEAD:refs/heads/release/1.0\t[rejected] (fetch first)\n" : ""
      Cutter::PushAnswer.new(out, @push == :pushed, "release/1.0")
    end
  end

  def initialize(fixes: [], problems: {}, push: :pushed)
    @clone = Clone.new(fixes.to_h { [it, problems[it.sha]] }, push)
  end

  attr_reader :clone

  def of(_branch, _changelog) = @clone
end
