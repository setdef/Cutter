# frozen_string_literal: true

require_relative "../lib/cutter/cutter_commit"
require_relative "../lib/cutter/checkout"

class RecordCommit
  AUTHOR = "github-actions[bot]"
  EMAIL = Cutter::Checkout::IDENTITY.fetch("GIT_COMMITTER_EMAIL")

  def initialize(author, email, subject)
    @author = author
    @email = email
    @subject = subject
  end

  def version = (Cutter::CutterCommit.new(@subject).recorded_version if @author == AUTHOR && @email == EMAIL)
end
