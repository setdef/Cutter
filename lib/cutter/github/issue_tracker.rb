# frozen_string_literal: true

require_relative "error"
require_relative "listed_issue"

module Cutter
  module GitHub
    class IssueTracker
      # The label on each issue Cutter files, which narrows the list of open
      # issues to Cutter's.
      LABEL = "cutter"

      def initialize(connection, repository)
        @connection = connection
        @path = "repos/#{repository}/issues"
      end

      def open_issues
        pages = @connection.request("GET", "#{@path}?state=open&labels=#{LABEL}&per_page=100").pages(@connection)
        pages.flatten.map { ListedIssue.new(it) }.select(&:ours?).map(&:open)
      end

      def file(title, body)
        # GitHub drops the labels of a new issue in silence when the token
        # lacks push access, and no later run finds an issue without LABEL.
        ListedIssue.new(@connection.request("POST", @path, body: { title:, body:, labels: [LABEL] }).json).open.to_s
      end

      def edit(number, body) = patch(number, body:)

      def close(number, body) = patch(number, body:, state: "closed", state_reason: "completed")

      private

      def patch(number, **fields) = @connection.request("PATCH", "#{@path}/#{number}", body: fields).check
    end
  end
end
