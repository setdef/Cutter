# frozen_string_literal: true

require "support/changelog_repository"

module WaitingEdit
  def self.problems(*commits, trunk: nil)
    ChangelogRepository.of(*commits, trunk:) do |repository|
      yield repository.working_copy
      repository.problems
    end
  end
end
