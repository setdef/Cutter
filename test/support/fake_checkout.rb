# frozen_string_literal: true

require "cutter/push_answer"
require "support/fake_released_commit"

class FakeCheckout
  include FakeReleasedCommit

  # A push that landed: the commit's message and files, and what pushed it,
  # :run for the run's token.
  Pushed = Data.define(:message, :files, :credentials)
  # The branch as the server has it: its name, the files at its tip, and
  # git's answers to the pushes still to come, each a refusal.
  Branch = Struct.new(:name, :files, :answers)
  # What git writes when GitHub refuses a push for the workflow files.
  WORKFLOWS = "!\tHEAD:refs/heads/trunk\t[remote rejected] (refusing to allow a GitHub App to create or update " \
              "workflow `.github/workflows/ci.yml` without `workflows` permission)\n"
  LOST = "!\tHEAD:refs/heads/trunk\t[rejected] (fetch first)\n"

  def initialize(files, answers: [], branch: "trunk")
    @branch = Branch.new(branch, files, answers.dup)
    @files = {}
    @events = []
  end

  def pushed = @events.grep(Pushed)

  def fetches = @events.count(:fetch)

  def folder = "checkout"

  def branch = @branch.name

  def fetch
    @events << :fetch
    @files = @branch.files.dup
  end

  def tip = "c0ffee#{pushed.size}".ljust(40, "0")

  def read(path) = @files[path]

  def write(path, text) = @files[path] = text

  def undoes?(_later, _commit) = true

  def stage
    tip = @branch.files
    (@files.keys | tip.keys).reject { @files[it] == tip[it] }
  end

  def commit(message) = @events << message

  def push = push_with(:run)

  def push_with(credentials)
    answer = @branch.answers.shift
    return lose(answer) if answer

    @events << Pushed.new(@events.last, @files, credentials)
    @branch.files = @files
    Cutter::PushAnswer.new("", true, branch)
  end

  private

  def lose(answer)
    # A rival push landed first, and the tip has a file of its own.
    @branch.files = @branch.files.merge("rival.txt" => @branch.answers.size.to_s) if answer == LOST
    Cutter::PushAnswer.new(answer, false, branch)
  end
end
