# frozen_string_literal: true

require_relative "archives"
require_relative "downloads"
require_relative "formula"
require_relative "heading"
require_relative "system_block"

module Cutter
  module Homebrew
    class FirstFormula
      def self.all(project, release) = Archives.of(release.names).map { new(project, release, it) }

      def initialize(project, release, archives)
        @project = project
        @archives = archives
        @downloads = Downloads.new(project.page, release, archives)
      end

      def formula(folder)
        Formula.new([*folder, "#{name}.rb"].join("/"), "#{[head, *systems, body].join("\n\n")}\nend\n")
      end

      private

      def name = @archives.program.downcase

      def head = Heading.new(name, @project).lines(@downloads).join("\n  ")

      def systems
        sole = @archives.sole_system
        [sole ? "  depends_on :#{sole}" : "", system("macos"), system("linux")].reject(&:empty?)
      end

      def system(name) = SystemBlock.new(name, @archives.on(name).values, @downloads.others(name)).to_s

      def body
        # The whole folder goes in, since a program may need the files beside
        # it. Homebrew takes the archive's one top folder off by itself.
        program = @archives.program
        <<-RUBY.chomp
  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"#{program}"
  end

  test do
    assert_path_exists bin/"#{program}"
  end
        RUBY
      end
    end
  end
end
