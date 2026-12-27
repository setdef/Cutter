# frozen_string_literal: true

module Cutter
  module OnlyInFile
    def backports = file_only.backports

    def branches = file_only.branches

    def per_push_workflow = file_only.per_push_workflow

    def winget = file_only.winget
  end
end
