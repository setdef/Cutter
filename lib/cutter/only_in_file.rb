# frozen_string_literal: true

module Cutter
  module OnlyInFile
    def backports = file_only.backports

    def branches = file_only.branches

    def per_push_workflow = file_only.per_push_workflow

    def tag_tested_commits_only? = file_only.tag_tested_commits_only?

    def tag_untested_commits? = file_only.tag_untested_commits?

    def winget = file_only.winget
  end
end
