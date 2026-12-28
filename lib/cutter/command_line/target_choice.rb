# frozen_string_literal: true

require_relative "../checkout_file"
require_relative "../settings_file"
require_relative "refusal"
require_relative "settings_sources"
require_relative "settings_target"
require_relative "usage_error"

module Cutter
  module CommandLine
    class TargetChoice
      # The settings file's folder, from the repository's root.
      FOLDER = File.dirname(SettingsFile::PATH)

      def initialize(options, repository)
        @options = options
        @repository = repository
      end

      def target
        name = @options.config_files.fetch(0, nil)
        free(name ? named(name) : in_repository)
      end

      private

      def free(target)
        raise Unwritten, "#{target.name} exists; run cutter lint to check it, or pass --force to write over it" if
          target.taken? && !@options.force?

        target
      end

      def named(name)
        if name == SettingsSources::STANDARD_INPUT
          raise UsageError, "init writes a file, not standard output; pass --dry-run to see what it would write"
        end

        SettingsTarget.new(File.expand_path(name, @options.directory), name)
      end

      def in_repository
        root = @repository.root
        # A symbolic link could take the file outside the repository.
        if CheckoutFile.new(root, FOLDER).linked?
          raise Refusal, "can't write #{SettingsFile::PATH}: #{FOLDER} is a symbolic link, and cutter init writes " \
                         "no file through one"
        end

        SettingsTarget.new(File.join(root, SettingsFile::PATH), SettingsFile::PATH)
      end
    end
  end
end
