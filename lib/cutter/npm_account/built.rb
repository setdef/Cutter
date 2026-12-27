# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "../npm/batch"
require_relative "builds"
require_relative "chosen"

module Cutter
  module NpmAccount
    class Built
      # Where `fledge build` writes a project's packages.
      FOLDER = "dist"
      NONE = "found no package.json to publish and no .tgz file in dist/; build the packages first, or give the name " \
             "of the main one: cutter connect npm NAME"
      AGAIN = "empty dist/ and build again, or give the name of the main one: cutter connect npm NAME"

      def initialize(project)
        @project = project
        @mains = Npm::Batch.new(Builds.new(File.join(project.root, FOLDER)).newest).mains
      end

      def chosen
        main = sole
        # A build from before the project had another name may still be there.
        raise CommandLine::Refusal, old(main) unless @project.names?(main.name)

        Chosen.of(main).from("#{FOLDER}/#{File.basename(main.path)}")
      end

      private

      def sole
        raise CommandLine::Refusal, NONE if @mains.empty?
        return @mains.fetch(0) if @mains.size == 1

        raise CommandLine::Refusal, "#{FOLDER} holds packages that don't go together: #{@mains.join(', ')}; #{AGAIN}"
      end

      def old(package) = "#{FOLDER} holds #{package}, and no file of the project has that name any more; #{AGAIN}"
    end
  end
end
