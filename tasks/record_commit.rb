# frozen_string_literal: true

require_relative "../lib/cutter/cutter_commit"
require_relative "../lib/cutter/checkout"

class RecordCommit
  AUTHOR = "github-actions[bot]"
  EMAIL = Cutter::Checkout::IDENTITY.fetch("GIT_COMMITTER_EMAIL")
  VERSION = /(?<=v)#{Cutter::CutterCommit::VERSION_TEXT}\z/

  def initialize(author, email, subject)
    @author = author
    @email = email
    @subject = subject
  end

  def version = (tags.first.to_s[VERSION] if tags.one?)

  private

  def tags = @author == AUTHOR && @email == EMAIL ? Cutter::CutterCommit.new(@subject).dated_tags : []
end
