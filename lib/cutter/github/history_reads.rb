# frozen_string_literal: true

require_relative "history_between"

module Cutter
  module GitHub
    module HistoryReads
      def commits(base, head) = history.commits(base, head)

      def recent_commits(head) = history.recent(head)

      def changed_files(commit) = history.changed_files(commit)

      private

      def history = HistoryBetween.new(connection, repository)
    end
  end
end
