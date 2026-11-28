# frozen_string_literal: true

require "cutter/push_answer"

# An in-memory checkout of trunk, for the tests of the record step. It holds
# trunk's files, and the checkout's since its last fetch, and records each
# fetch, commit, and push. Each push takes the next of `answers`, git's
# answers to a push that didn't land, until none is left; before a push
# that loses the race, someone else pushes to trunk.
class FakeCheckout
  Pushed = Data.define(:message, :files)
  LOST = "!\tHEAD:refs/heads/trunk\t[rejected] (fetch first)\n"

  def initialize(files, answers: [])
    @trunk = files
    @files = {}
    @answers = answers.dup
    @events = []
  end

  def pushed = @events.grep(Pushed)

  def fetches = @events.count(:fetch)

  def folder = "checkout"

  def fetch
    @events << :fetch
    @files = @trunk.dup
  end

  # Trunk's tip after each push has a SHA of its own.
  def tip = "c0ffee#{pushed.size}".ljust(40, "0")

  def read(path) = @files[path]

  def write(path, text) = @files[path] = text

  def stage = (@files.keys | @trunk.keys).reject { @files[it] == @trunk[it] }

  def commit(message) = @events << message

  def push
    answer = @answers.shift
    return lose(answer) if answer

    @events << Pushed.new(@events.last, @files)
    @trunk = @files
    Cutter::PushAnswer.new("", true)
  end

  private

  def lose(answer)
    @trunk = @trunk.merge("rival.txt" => @answers.size.to_s) if answer == LOST
    Cutter::PushAnswer.new(answer, false)
  end
end
