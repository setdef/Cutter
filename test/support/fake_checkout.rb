# frozen_string_literal: true

require "cutter/push_answer"

class FakeCheckout
  # A push that landed: the commit's message and files, and what pushed it,
  # :run for the run's token.
  Pushed = Data.define(:message, :files, :credentials)
  # Trunk as the server has it: the files at its tip, and git's answers to
  # the pushes still to come, each a refusal.
  Branch = Struct.new(:files, :answers)
  # What git writes when somebody else pushed first.
  LOST = "!\tHEAD:refs/heads/trunk\t[rejected] (fetch first)\n"

  def initialize(files, answers: [])
    @branch = Branch.new(files.dup, answers.dup)
    @files = {}
    @events = []
  end

  def pushed = @events.grep(Pushed)

  def fetches = @events.count(:fetch)

  def folder = "checkout"

  def branch = "trunk"

  def fetch
    @events << :fetch
    @files = @branch.files.dup
  end

  def tip = "c0ffee#{pushed.size}".ljust(40, "0")

  def read(path) = @files[path]

  def write(path, text) = @files[path] = text

  def stage
    tip = @branch.files
    (@files.keys | tip.keys).reject { @files[it] == tip[it] }
  end

  def commit(message) = @events << message

  def push = push_with(:run)

  def push_with(credentials)
    answer = @branch.answers.shift
    return lose(answer) if answer

    land(credentials)
    Cutter::PushAnswer.new("", true, branch)
  end

  private

  def land(credentials)
    message = @events.last
    # A push of what the branch has already changes nothing.
    @events << Pushed.new(message, @files, credentials) if message.is_a?(String)
    @branch.files = @files
  end

  def lose(answer)
    # A rival push landed first, and the tip has a file of its own.
    @branch.files["rival.txt"] = @branch.answers.size.to_s if answer == LOST
    Cutter::PushAnswer.new(answer, false, branch)
  end
end
