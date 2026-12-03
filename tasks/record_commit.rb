# frozen_string_literal: true

require_relative "../lib/cutter/build_cop/commit"
require_relative "../lib/cutter/checkout"

class RecordCommit
  AUTHOR = "github-actions[bot]"
  EMAIL = Cutter::Checkout::IDENTITY.fetch("GIT_COMMITTER_EMAIL")
  SUBJECT = Cutter::BuildCop::Commit::RECORD

  def initialize(author, email, subject)
    @author = author
    @email = email
    @subject = subject
  end

  def version = (SUBJECT.match(@subject)&.[](:version) if @author == AUTHOR && @email == EMAIL)
end
