# frozen_string_literal: true

require_relative "kept_files"
require_relative "local_news"
require_relative "lockfile_lint"
require_relative "working_tree"
require_relative "../target_versions"

module Cutter
  module CommandLine
    class LocalCheckout
      def initialize(repository, every)
        @repository = repository
        @every = every
        @lockfiles = LockfileLint.new(repository.root, repository)
        @tags = nil
      end

      def every? = @every

      def root = @repository.root

      def kept(project) = KeptFiles.new(project, project.unlisted? && !@every ? [] : stated(project))

      def left_out(project, files) = @lockfiles.messages(project.declared_files, files)

      private

      def stated(project)
        tree = WorkingTree.new(@repository)
        project.files_at(tree, LocalNews.new(project, tags), TargetVersions.new(nil)).to_a
      end

      def tags = @tags ||= @repository.merged_tags
    end
  end
end
