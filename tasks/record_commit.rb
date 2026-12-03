# frozen_string_literal: true

class RecordCommit
  AUTHOR = "github-actions[bot]"
  SUBJECT = %r{\Achore: record [\w.@/-]*v(?<version>\d+\.\d+\.\d+) in the changelog\z}

  def initialize(author, subject)
    @author = author
    @subject = subject
  end

  def version = (SUBJECT.match(@subject)&.[](:version) if @author == AUTHOR)
end
