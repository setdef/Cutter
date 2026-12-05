# frozen_string_literal: true

require_relative "../checkout_file"
require_relative "../file_settings"
require_relative "../github/raw_text"
require_relative "../settings_file"
require_relative "../settings_text"
require_relative "disk_file"
require_relative "refusal"

module Cutter
  module CommandLine
    module SettingsSources
      # The name that stands for standard input, as many programs take it.
      STANDARD_INPUT = "-"

      # What cutter lint says of the settings file at the root, when it or
      # its folder is a symbolic link.
      LINKED = "can't read #{SettingsFile::PATH}: it is a symbolic link, or is in a folder that is one, and " \
               "cutter lint reads no settings file through one".freeze

      def self.named(names, folder, input)
        names.map { it == STANDARD_INPUT ? Piped.new(input) : Named.new(it, folder) }
      end

      def self.at(root)
        # A symbolic link could take the read outside the repository, and
        # one to something that is no file would look like no file.
        raise Refusal, LINKED if CheckoutFile.new(root, SettingsFile::PATH).linked?

        File.file?(File.join(root, SettingsFile::PATH)) ? Named.new(SettingsFile::PATH, root) : None.new
      end

      class Named
        def initialize(name, folder)
          @name = name
          @folder = folder
          @text = nil
        end

        # @dynamic name
        attr_reader :name

        def files = [@name]

        def text = @text ||= DiskFile.new(File.expand_path(@name, @folder), @name).text

        def settings = SettingsText.new(text).settings
      end

      class Piped
        def initialize(input)
          @input = input
          @text = nil
        end

        def name = "(standard input)"

        def files = [name]

        def text = @text ||= GitHub::RawText.new(@input.read.to_s).to_s

        def settings = SettingsText.new(text).settings
      end

      class None
        def initialize
          # Without the file, the workflows read their inputs, whose defaults
          # are the settings a file with no keys gives.
          @settings = FileSettings.new({})
        end

        # @dynamic settings
        attr_reader :settings

        def name = SettingsFile::PATH

        def files = []

        def text = ""
      end
    end
  end
end
