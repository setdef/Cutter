# frozen_string_literal: true

require_relative "../lib/cutter/build_cop/commit"

class PendingCommit
  def initialize(edit, message)
    @edit = edit
    @message = message
  end

  def short = @edit

  def label = @edit.capitalize

  def parent = "HEAD"

  def onto = "HEAD"

  def recorded = nil

  def reverted = @message.scan(Cutter::BuildCop::Commit::REVERTED).flatten
end
