# frozen_string_literal: true

require_relative "../lib/cutter/build_cop/commit"

class RecordCommit
  AUTHOR = "github-actions[bot]"
  SUBJECT = Cutter::BuildCop::Commit::RECORD

  def initialize(author, subject)
    @author = author
    @subject = subject
  end

  def version = (SUBJECT.match(@subject)&.[](:version) if @author == AUTHOR)
end
