# frozen_string_literal: true

require "cutter/push_answer"

class FakeLineClones
  # What a test sets each clone to do: the fixes it lists, each with the
  # problem that carrying it gives, nil for none; how it pushes, `:pushed`
  # or `:raced`; and the one commit since which a carried fix changes a
  # workflow file, which the push rule asks about.
  Settings = Data.define(:fixes, :push, :changing)

  class Clone
    def initialize(settings)
      # The line's clone lists the fixes a test gives it and carries each
      # unless the test gives a problem for it.
      @settings = settings
      @log = []
      @tip = "c" * 40
    end

    attr_reader :tip

    def carried = @log.grep(String)

    def pushes = @log.grep(Symbol)

    def fixes(_released) = @settings.fixes.keys

    def carry(fix) = @settings.fixes.fetch(fix).tap { @log << fix.sha unless it }

    def push = answer(:run)

    def push_with(credentials) = answer(credentials)

    def workflows_changed?(since) = since == @settings.changing

    private

    def answer(token)
      @log << token
      push = @settings.push
      out = push == :raced ? "!\tHEAD:refs/heads/release/1.0\t[rejected] (fetch first)\n" : ""
      Cutter::PushAnswer.new(out, push == :pushed, "release/1.0")
    end
  end

  def initialize(fixes: [], problems: {}, push: :pushed, changing: nil)
    @clone = Clone.new(Settings.new(fixes.to_h { [it, problems[it.sha]] }, push, changing))
  end

  attr_reader :clone

  def of(_branch, _changelog) = @clone
end
