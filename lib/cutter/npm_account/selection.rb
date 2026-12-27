# frozen_string_literal: true

require "English"
require "json"
require_relative "../command_line/disk_file"
require_relative "../command_line/refusal"
require_relative "../npm/manifest"
require_relative "../npm/package"
require_relative "../npm/unreadable"
require_relative "built"
require_relative "chosen"

module Cutter
  module NpmAccount
    class Selection
      MANIFEST = "package.json"

      def initialize(words, project)
        @words = words
        @project = project
      end

      def chosen
        @words.empty? ? found : Chosen.all(@words.map { named(it) })
      rescue Npm::Unreadable
        raise CommandLine::Refusal, $ERROR_INFO.to_s
      end

      private

      def named(word)
        return Chosen.of(Npm::Package.read(@project.path(word))) if word.end_with?(".tgz")
        unless Npm::Manifest::NAME.match?(word)
          raise CommandLine::Refusal, "#{word.inspect} is no name of an npm package"
        end

        Chosen.new([word])
      end

      def found
        manifest = stated
        manifest ? Chosen.of(manifest).from(MANIFEST) : Built.new(@project).chosen
      end

      def stated
        path = File.join(@project.root, MANIFEST)
        return unless File.file?(path)

        document = JSON.parse(CommandLine::DiskFile.new(path, MANIFEST).text)
        Npm::Manifest.new(document) unless document.is_a?(Hash) && document["private"]
      rescue JSON::ParserError
        raise CommandLine::Refusal, "#{MANIFEST} is no JSON"
      end
    end
  end
end
