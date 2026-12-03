# frozen_string_literal: true

require "cutter/git"
require "cutter/push_answer"

class FakeLineClones
  # What a test sets each clone to do: the fixes it lists, each with the
  # problem that carrying it gives, nil for none; how it pushes, `:pushed`,
  # `:raced`, `:refused`, `:denied`, or `:failed`; and the one commit since
  # which a carried fix changes a workflow file, which the push rule asks
  # about, and the message of the FetchDenied that listing the fixes raises,
  # or nil.
  Settings = Data.define(:fixes, :push, :changing, :denied)

  # What each push that didn't land writes, on standard output and standard
  # error: another push came first, a rule of GitHub's refused it, GitHub
  # refused the token, and it failed with no refusal at all.
  WRITTEN = {
    raced: ["!\tHEAD:refs/heads/release/1.0\t[rejected] (fetch first)\n", ""],
    refused: ["!\tHEAD:refs/heads/release/1.0\t[remote rejected] (protected branch hook declined)\n", ""],
    denied: ["", "fatal: unable to access 'https://github.com/acme/invoice/': The requested URL returned error: 403\n"],
    failed: ["", "fatal: unable to access 'https://github.com/acme/invoice/': Could not resolve host\n"]
  }.freeze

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

    def fixes(_released)
      @settings.denied&.then { raise Cutter::FetchDenied, it }
      @settings.fixes.keys
    end

    def carry(fix) = @settings.fixes.fetch(fix).tap { @log << fix.sha unless it }

    def push = answer(:run)

    def push_with(credentials) = answer(credentials)

    def workflows_changed?(since) = since == @settings.changing

    private

    def answer(token)
      @log << token
      push = @settings.push
      out, err = WRITTEN.fetch(push, ["", ""])
      Cutter::PushAnswer.new(out, push == :pushed, "release/1.0", err)
    end
  end

  def initialize(fixes: [], problems: {}, push: :pushed, changing: nil, denied: nil)
    @clone = Clone.new(Settings.new(fixes.to_h { [it, problems[it.sha]] }, push, changing, denied))
  end

  attr_reader :clone

  def of(_branch, _changelog) = @clone
end
