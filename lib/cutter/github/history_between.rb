# frozen_string_literal: true

require_relative "new_tag"
require_relative "repository_path"
require_relative "../build_cop/changed_files"
require_relative "../build_cop/commit"

module Cutter
  module GitHub
    class HistoryBetween
      def self.commit(json)
        BuildCop::Commit.new(sha: json.fetch("sha"), message: json.fetch("commit").fetch("message"),
                             parents: json.fetch("parents").map { it.fetch("sha") })
      end

      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def commits(base, head)
        # A branch's name may hold `/`, and a `#` or `?` in it would end the
        # path, so each of its parts is encoded on its own.
        path = "#{@repository}/compare/#{base}...#{RepositoryPath.new(head)}?per_page=100"
        pages(path).flat_map { it.fetch("commits") }.map { HistoryBetween.commit(it) }
      end

      def own(head)
        # By their author, Cutter's commits are found however many others came
        # since. One page: what a run looks for is among the newest.
        query = URI.encode_www_form(sha: head, author: NewTag::TAGGER.fetch(:email), per_page: 100)
        @connection.request("GET", "#{@repository}/commits?#{query}").json.map { HistoryBetween.commit(it) }
      end

      def changed_files(commit)
        files = pages("#{@repository}/commits/#{commit}?per_page=100").flat_map { it.fetch("files") }
        # A file renamed out of a folder changes the folder too.
        paths = files.flat_map { it.values_at("filename", "previous_filename").compact }
        # A rename lists one file, though it gives two paths, and the limit
        # counts files.
        BuildCop::ChangedFiles.new(paths, listed: files.size)
      end

      private

      def pages(path) = @connection.request("GET", path).pages(@connection)
    end
  end
end
